import 'dart:io';

import 'package:lcs_new_age/politics/views.dart';

import 'save_export.dart';

typedef _Json = Map<String, dynamic>;
Iterable<_Json> _items(Object? value) => (value! as List).cast<_Json>();

const _elite = 'eliteLiberal';
int _count(Iterable<Object?> values) => values.where((v) => v == _elite).length;
String _percent(num value) => '${value.toStringAsFixed(2)}%';

class _Snapshot {
  _Snapshot(File file) : save = readSave(file);

  final ParsedSave save;
  _Json get data => save.data;
  late final id = data['uniqueGameId'].toString();
  late final date = DateTime.parse(data['date'] as String);
  late final politics = data['politics'] as _Json;
  late final opinions = (politics['publicOpinion'] as _Json)
      .cast<String, num>();
  late final laws = (politics['laws'] as _Json).cast<String, String>();
  late final executive = (politics['exec'] as _Json).cast<String, String>();
  late final funds = (data['ledger'] as _Json)['_funds'] as num;
  late final pool = _items((data['lcs'] as _Json)['pool']).where(
    (p) =>
        p['align'] == 'liberal' && p['alive'] == true && p['missing'] == false,
  );

  // Match Politics.publicMood. View.issues also includes two media ratings.
  late final issues = {
    for (final issue in View.values.take(View.amRadio.index))
      issue.name:
          opinions[issue.name] ??
          (throw FormatException('Pauta ausente “${issue.name}”.')),
  };
  double get mood => issues.values.reduce((a, b) => a + b) / issues.length;

  String majority(String body) {
    final seats = politics[body] as List;
    return '${_count(seats)}/${seats.length ~/ 2 + 1}';
  }

  Iterable<String> overview() sync* {
    final low = issues.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    yield 'Export $id ${date.toIso8601String().split('T').first}  US\$$funds';
    yield 'Pautas ${issues.length} = ${_percent(mood)} | aprovação LCS ${_percent(opinions['lcsLiked']!)}';
    yield 'Menores %  ${low.take(5).map((e) => "${e.key} ${e.value.toStringAsFixed(1)}").join(" · ")}';
    final levels = <String, int>{};
    for (final rank in laws.values) {
      levels[rank] = (levels[rank] ?? 0) + 1;
    }
    yield 'Leis  ${levels.entries.map((e) => "${e.key} ${e.value}").join(" · ")}';
    yield 'Elite/meta  leis ${_count(laws.values)}/${laws.length} · Câmara ${majority("house")} · Senado ${majority("senate")} · Corte ${majority("court")} · Executivo ${_count(executive.values)}/${executive.length} · CCS ${data["ccsState"]}';
    final regulars = pool.where((p) => p['sleeperAgent'] == false).toList();
    final sleepers = pool.where((p) => p['sleeperAgent'] == true).length;
    yield 'Vivos localizados  regulares ${regulars.length} · infiltrados $sleepers';
    regulars.sort((a, b) => (b['heat'] as num).compareTo(a['heat'] as num));
    final hot = regulars.where((p) => (p['heat'] as num) > 0).take(3);
    if (hot.isNotEmpty) {
      // Creature.heat in game can be higher because of outstanding charges.
      yield 'Calor gravado (mín.)  ${hot.map((p) => "${p['name']} ${p['heat']}@${p['locationId']}").join(" · ")}';
    }
    yield* _pressure();
  }

  Iterable<String> _pressure() sync* {
    final sites = _items(
      data['cities'],
    ).expand((c) => _items(c['districts'])).expand((d) => _items(d['sites']));
    final pressure = <String>[];
    for (final site in sites.where((s) => s['controller'] == 'lcs')) {
      final siege = site['siege'] as _Json;
      final alerts = [
        if (siege['underAttack'] == true) 'ataque',
        if (siege['activeSiegeType'] != 'none')
          siege['activeSiegeType'] as String,
        for (final e in siege.entries)
          if (e.key.toLowerCase().startsWith('timeuntil') &&
              (e.value as num) >= 0)
            '${e.key.substring('timeuntil'.length)}=${e.value}',
      ];
      if (alerts.isNotEmpty) yield '! Site${site['id']} ${alerts.join(" ")}';
      if ((site['heat'] as num) > 0) {
        pressure.add('${site['id']}=${site['heat']}');
      }
    }
    if (pressure.isNotEmpty) {
      yield 'Pressão (base=valor)  ${pressure.join(" ")}';
    }
  }

  Iterable<String> compare(_Snapshot old) sync* {
    if (old.id != id ||
        old.date.isAfter(date) ||
        old.save.meta.played.isAfter(save.meta.played)) {
      throw const FormatException('Confira campanha e ordem dos exports.');
    }
    String delta(num diff, [int digits = 0]) =>
        '${diff >= 0 ? "+" : ""}${diff.toStringAsFixed(digits)}';
    final changed = [
      for (final e in laws.entries)
        if (old.laws[e.key] != e.value)
          '${e.key} ${old.laws[e.key]}→${e.value}',
    ];
    yield 'Δ desde ${old.date.toIso8601String().split("T").first}  pautas ${delta(mood - old.mood, 2)} pp · LCS ${delta(opinions["lcsLiked"]! - old.opinions["lcsLiked"]!, 2)} pp · caixa ${delta(funds - old.funds)}';
    yield 'Δ elite  ${[
      for (final body in ['house', 'senate', 'court']) '$body ${delta(_count(politics[body] as List) - _count(old.politics[body] as List))}',
      'exec ${delta(_count(executive.values) - _count(old.executive.values))}',
    ].join(" · ")}';
    yield changed.isEmpty
        ? 'Leis sem mudança'
        : 'Δ leis  ${changed.join(" · ")}';
  }
}

String brief(File file, [File? previous]) {
  final current = _Snapshot(file);
  return [
    ...current.overview(),
    if (previous != null) ...current.compare(_Snapshot(previous)),
  ].join('\n');
}

String roster(File file, String filter) {
  if (filter.trim().isEmpty) throw const FormatException('Falta o filtro.');
  final pattern = RegExp(filter, caseSensitive: false, unicode: true);
  final pool = _Snapshot(file).pool;
  final names = {for (final p in pool) p['id']: p['name']};
  final lines = <String>[];
  for (final p in pool) {
    final activity = p['activity'] as _Json;
    final charges = p['wantedForCrimes'] as _Json?;
    final line = [
      p['name'] as String,
      if (p['locationId'] != null) '@${p["locationId"]}',
      if (p['sleeperAgent'] == true) 'infiltrado',
      activity['type'] as String,
      if (activity['skill'] != null) activity['skill'] as String,
      'J${p["juice"]}',
      if (p['isDriver'] == true) 'motorista',
      if (charges != null && charges.values.any((n) => (n as num) > 0))
        'procurado',
      if (names[p['hireId']] case final String leader) '← $leader',
    ].join(' ');
    if (pattern.hasMatch(line)) lines.add(line);
  }
  if (lines.isEmpty) return 'Sem correspondências.';
  const limit = 12;
  return [
    ...lines.take(limit),
    if (lines.length > limit)
      '+${lines.length - limit} demais. Refine o filtro.',
  ].join('\n');
}
