import 'dart:convert';
import 'dart:io';

import 'src/playtest_brief.dart';
import 'src/playtest_screen.dart';

const _usage = '''dart tooling/playtest/playtest.dart brief EXPORT [ANTERIOR]
dart tooling/playtest/playtest.dart roster EXPORT FILTRO
dart tooling/playtest/playtest.dart SESSÃO [--menu|--full]
dart tooling/playtest/playtest.dart SESSÃO ID TECLA [RESULTADO [TECLA RESULTADO]...] [--menu|--full]
dart tooling/playtest/playtest.dart SESSÃO ID --plan ARQUIVO [--menu|--full]''';

class _Browser {
  _Browser(this.session);

  final String session;
  final sent = <String>[];
  String? current;
  String? pending;

  Future<String> _eval(String expression) async {
    final result = await Process.run(
      'agent-browser',
      [
        '--config',
        File.fromUri(Platform.script.resolve('agent-browser.json')).path,
        '--session',
        session,
        '--json',
        'eval',
        '''(() => {
        const b = document.getElementById("lcs-playtest-buffer");
        if (!navigator.userAgent.includes("HeadlessChrome")) return null;
        if (!b || new URLSearchParams(location.search).get("playtest") !== "1") return null;
        $expression
      })()''',
      ],
      environment: {
        'AGENT_BROWSER_HEADED': '0',
        'AGENT_BROWSER_DEFAULT_TIMEOUT': '15000',
      },
    );
    if (result.exitCode != 0) {
      throw const FormatException('Falha no agent-browser. Confira a sessão.');
    }
    final Object? response = jsonDecode(result.stdout as String);
    if (response case {'success': true, 'data': {'result': String text}}) {
      return text;
    }
    throw const FormatException('Confira a sessão headless e ?playtest=1.');
  }

  Future<String> read() async {
    current = null;
    final text = await _eval('return b.textContent;');
    current = text;
    if (text.trim().isEmpty) {
      throw const FormatException('Tela vazia. Registre antes de prosseguir.');
    }
    return text;
  }

  Future<String> move(Plan plan, String expected, String key) async {
    pending = key;
    // Compare and enqueue in the same browser task, even across different clients.
    final status = await _eval('''
      if (b.textContent !== ${jsonEncode(expected)} || b.hasAttribute("data-key")) return "changed";
      b.setAttribute("data-key", ${jsonEncode(key == "Space" ? " " : key)});
      return "queued";
    ''');
    pending = null;
    if (status != 'queued') {
      await read();
      throw const FormatException(
        'Tela mudou ou tecla pendente. Envio recusado.',
      );
    }
    sent.add(key);
    final clock = Stopwatch()..start();
    String? candidate;
    do {
      await Future<void>.delayed(Duration(milliseconds: plan.pollMs));
      final text = await read();
      plan.checkScreen(text);
      if (text == candidate && text != expected) return text;
      candidate = text;
    } while (clock.elapsedMilliseconds < plan.timeoutMs);
    throw const FormatException('Sem mudança estável após a tecla.');
  }

  Future<void> run(String? id, Plan? plan, Display mode) async {
    String? initial;
    var ok = false;
    try {
      initial = await read();
      if (id != null && id != screenId(session, initial)) {
        throw const FormatException('ID antigo ou de outra sessão.');
      }
      if (plan != null) {
        await plan.play(initial, (screen, key) => move(plan, screen, key));
      }
      ok = true;
    } finally {
      final text = pending == null ? current : null;
      final keys = [...sent, if (pending != null) '$pending?'];
      if (keys.isNotEmpty && !ok) {
        stderr.writeln(
          'Lote interrompido. Confira a tela antes de outra tecla.',
        );
      }
      final header = [
        if (text != null && text.trim().isNotEmpty) screenId(session, text),
        if (keys.isNotEmpty) 'teclas ${keys.join(" ")}',
      ];
      stdout.writeln(header.join(' '));
      if (text != null) {
        stdout.writeln(
          renderScreen(
            text,
            previous: ok && plan != null ? initial : null,
            mode: !ok && mode == Display.menu ? Display.compact : mode,
          ),
        );
      }
    }
  }
}

Future<void> _session(
  String session,
  String? id,
  Plan? plan,
  Display mode,
) async {
  if (!RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_-]*$').hasMatch(session) ||
      (id != null && !RegExp(r'^[0-9a-f]{8}$').hasMatch(id))) {
    throw const FormatException(_usage);
  }
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) throw const FormatException('Falta HOME.');
  final dir = Directory('$home/.cache/lcs-playtest')
    ..createSync(recursive: true);
  final lock = File(
    '${dir.path}/$session.lock',
  ).openSync(mode: FileMode.append);
  try {
    try {
      lock.lockSync(FileLock.exclusive);
    } on FileSystemException {
      throw const FormatException('Sessão ocupada. Aguarde o controlador.');
    }
    await _Browser(session).run(id, plan, mode);
  } finally {
    lock.closeSync();
  }
}

Future<void> main(List<String> args) async {
  try {
    if (args.isEmpty || args.first == '--help') {
      stdout.writeln(_usage);
      return;
    }
    if (args.first == 'brief') {
      if (args.length != 2 && args.length != 3) {
        throw const FormatException(_usage);
      }
      stdout.writeln(
        brief(File(args[1]), args.length == 3 ? File(args[2]) : null),
      );
      return;
    }
    if (args.first == 'roster') {
      if (args.length != 3) throw const FormatException(_usage);
      stdout.writeln(roster(File(args[1]), args[2]));
      return;
    }
    final tail = args.skip(1).toList();
    final mode = switch (tail.lastOrNull) {
      '--full' => Display.full,
      '--menu' => Display.menu,
      _ => Display.compact,
    };
    if (mode != Display.compact) tail.removeLast();
    if (tail.isEmpty) return await _session(args.first, null, null, mode);
    if (tail.length < 2) throw const FormatException(_usage);
    final id = tail.removeAt(0);
    final Plan plan;
    if (tail.first == '--plan') {
      if (tail.length != 2) throw const FormatException(_usage);
      final raw = tail.last == '-'
          ? await stdin.transform(utf8.decoder).join()
          : File(tail.last).readAsStringSync();
      plan = Plan.parse(jsonDecode(raw));
    } else {
      plan = Plan.inline(tail);
    }
    await _session(args.first, id, plan, mode);
  } on FormatException catch (e) {
    stderr.writeln('Parou. ${e.message}');
    exitCode = 1;
  } on FileSystemException catch (e) {
    stderr.writeln('Arquivo indisponível. ${e.path}');
    exitCode = 1;
  } on ProcessException {
    stderr.writeln('Confira a instalação de agent-browser.');
    exitCode = 1;
  } on TypeError {
    stderr.writeln('Dados incompletos ou incompatíveis.');
    exitCode = 1;
  }
}
