import 'dart:convert';

import 'package:archive/archive.dart' show getCrc32;

String screenId(String session, String text) => getCrc32(
  utf8.encode('$session\u0000$text'),
).toRadixString(16).padLeft(8, '0');

enum Display { compact, menu, full }

String renderScreen(
  String text, {
  String? previous,
  Display mode = Display.compact,
}) {
  if (mode == Display.full) return text;
  List<String> rows(String value) =>
      value.split('\n').map((line) => line.trimRight()).toList();
  final current = rows(text);
  final compact = current.join('\n').trimRight();
  if (mode == Display.menu) {
    final shortcut = RegExp(r'(?:^|\s)[A-Za-z0-9] - \S');
    final keys = current
        .where(shortcut.hasMatch)
        .map((line) => line.trimLeft());
    return keys.isEmpty ? compact : ['Só atalhos', ...keys].join('\n');
  }
  if (text == previous) return '= mesma tela';
  if (previous == null) return compact;
  final old = rows(previous);
  if (current.length != old.length) return compact;
  final changes = <String>[];
  for (var i = 0; i < current.length; i++) {
    if (old[i] != current[i]) {
      changes.add('${i + 1}|${current[i].isEmpty ? '-' : current[i]}');
    }
  }
  final visible = current.where((row) => row.isNotEmpty).length;
  final diff = 'Δ\n${changes.join('\n')}';
  return changes.isNotEmpty &&
          changes.length * 2 < visible &&
          diff.length < compact.length
      ? diff
      : compact;
}

RegExp _pattern(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Padrão vazio ou inválido.');
  }
  final multi = value.startsWith('(?m)');
  final re = RegExp(
    multi ? value.substring(4) : value,
    multiLine: multi,
    unicode: true,
  );
  if (re.hasMatch('')) {
    throw const FormatException('Padrão aceita texto vazio.');
  }
  return re;
}

String _key(Object? key) {
  if (key is! String ||
      !RegExp(
        r'^(?:[a-zA-Z0-9.,\[\]/?<>+-]|Enter|Escape|Tab|Backspace|ArrowUp|ArrowDown|ArrowLeft|ArrowRight|Space)$',
      ).hasMatch(key)) {
    throw const FormatException('Tecla inválida.');
  }
  return key;
}

typedef _Json = Map<String, dynamic>;

void _fields(_Json data, Set<String> valid) {
  for (final name in data.keys) {
    if (!valid.contains(name)) {
      throw FormatException('Campo desconhecido “$name”.');
    }
  }
}

class MenuStep {
  MenuStep(this.key, this.before, this.after, [this.choice]);

  factory MenuStep.parse(Object? step) {
    if (step is! _Json ||
        step.containsKey('key') == step.containsKey('choice')) {
      throw const FormatException('Use key ou choice por passo.');
    }
    _fields(step, {'key', 'choice', 'before', 'after', 'allowUnchanged'});
    if ((step['allowUnchanged'] ?? false) != false) {
      throw const FormatException('O lote exige mudança visível.');
    }
    final choice = step.containsKey('choice') ? _pattern(step['choice']) : null;
    // The empty alternative lets us inspect capture count before any key is sent.
    if (choice != null &&
        RegExp(
              '|${choice.pattern}',
              unicode: true,
            ).firstMatch('')!.groupCount ==
            0) {
      throw const FormatException(
        'Falta o grupo de captura da tecla em choice.',
      );
    }
    return MenuStep(
      step.containsKey('key') ? _key(step['key']) : null,
      _pattern(step['before']),
      _pattern(step['after']),
      choice,
    );
  }

  final String? key;
  final RegExp? before, after, choice;

  String resolve(String text) {
    if (before?.hasMatch(text) == false) {
      throw const FormatException('Tela de origem inesperada.');
    }
    if (key != null) return key!;
    final matches = choice!.allMatches(text).toList();
    if (matches.length != 1 ||
        !RegExp(r'^[A-Za-z0-9]$').hasMatch(matches.single.group(1) ?? '')) {
      throw const FormatException('Opção ausente, ambígua ou sem tecla.');
    }
    return matches.single.group(1)!;
  }
}

class Plan {
  Plan(this.steps, this.stops, {this.pollMs = 120, this.timeoutMs = 5000}) {
    if (steps.isEmpty || steps.length > 30) {
      throw const FormatException('Use de 1 a 30 passos.');
    }
  }

  factory Plan.inline(List<String> args) {
    if (args.length == 1) {
      return Plan([MenuStep(_key(args.single), null, null)], []);
    }
    if (args.length.isOdd) {
      throw const FormatException('Use pares TECLA RESULTADO.');
    }
    return Plan([
      for (var i = 0; i < args.length; i += 2)
        MenuStep(_key(args[i]), null, _pattern(args[i + 1])),
    ], []);
  }

  factory Plan.parse(Object? json) {
    if (json is! _Json || json['steps'] is! List) {
      throw const FormatException('Falta a lista steps.');
    }
    _fields(json, {'steps', 'stops', 'pollMs', 'timeoutMs'});
    final stops = json['stops'] ?? [];
    final poll = json['pollMs'] ?? 120;
    final timeout = json['timeoutMs'] ?? 5000;
    if (stops is! List ||
        poll is! int ||
        poll < 10 ||
        poll > 2000 ||
        timeout is! int ||
        timeout < 2 * poll ||
        timeout > 30000) {
      throw const FormatException('Tempos ou paradas inválidos.');
    }
    return Plan(
      (json['steps'] as List).map(MenuStep.parse).toList(),
      stops.map(_pattern).toList(),
      pollMs: poll,
      timeoutMs: timeout,
    );
  }

  final List<MenuStep> steps;
  final List<RegExp> stops;
  final int pollMs, timeoutMs;

  void checkScreen(String text) {
    if (text.trim().isEmpty) throw const FormatException('Tela vazia.');
    for (final stop in stops) {
      if (stop.hasMatch(text)) {
        throw FormatException('Parada “${stop.pattern}”.');
      }
    }
  }

  Future<String> play(
    String text,
    Future<String> Function(String, String) move,
  ) async {
    checkScreen(text);
    for (final (i, step) in steps.indexed) {
      try {
        final next = await move(text, step.resolve(text));
        checkScreen(next);
        if (next == text || step.after?.hasMatch(next) == false) {
          throw const FormatException('Resultado da tecla não confirmado.');
        }
        text = next;
      } on FormatException catch (e) {
        throw FormatException('Passo ${i + 1}/${steps.length}. ${e.message}');
      }
    }
    return text;
  }
}
