import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

const _ptBrMethodsBySource = <String, String>{
  'by lethal injection': 'por injeção letal',
  'on the cross': 'na cruz',
  'in a fire ant nest': 'em um ninho de formigas de fogo',
  'in a sewage digester vat': 'em uma cuba digestora de esgoto',
  'in the guillotine': 'na guilhotina',
  'in the gallows': 'no cadafalso',
  'in the electric chair': 'na cadeira elétrica',
};

Map<String, String> _loadLocaleCatalog(String locale) {
  final entries = <String, String>{};
  final pattern = RegExp('^app_${RegExp.escape(locale)}_part\\d+\\.arb\$');
  for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
    if (!pattern.hasMatch(file.path.split('/').last)) continue;
    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final entry in decoded.entries) {
      if (entry.key.startsWith('@') || entry.value is! String) continue;
      entries[entry.key] = entry.value as String;
    }
  }
  return entries;
}

String _renderDeathPenaltyArticle(
  String template, {
  required String method,
  required String time,
  required String facility,
}) {
  return LcsI18n.processString(template, {
    'state': 'Idaho',
    'method': method,
    'victim': 'Rob Hannemann',
    'time': time,
    'facility': facility,
    'victimLast': 'Hannemann',
    'year': '2061',
    'evidence': 'uma confissão de outro condenado',
    'reason': 'Ele foi considerado culpado em um tribunal. Fim de discussão.',
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final englishCatalog = _loadLocaleCatalog('en_US');
  final sourceTemplateKey = englishCatalog.keys.singleWhere(
    (key) =>
        key.startsWith('{state} - An innocent citizen has been put to death'),
  );

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    laws[Law.deathPenalty] = DeepAlignment.moderate;
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(LcsI18n.reset);

  test('pt_BR JUSTIÇA MORTA renders every execution method naturally', () {
    final facility = LcsI18n.processString('{name} Correctional Facility', {
      'name': 'Pendergrass',
    });
    expect(facility, 'Instituição Correcional Pendergrass');

    final time = LcsI18n.processString('{hour}:{tens}{ones} {period}', {
      'hour': 2,
      'tens': 1,
      'ones': 4,
      'period': LcsI18n.tr('PM'),
    });
    expect(time, '2:14 da tarde');

    for (final entry in _ptBrMethodsBySource.entries) {
      final method = LcsI18n.tr(entry.key);
      expect(method, entry.value, reason: entry.key);

      final rendered = _renderDeathPenaltyArticle(
        sourceTemplateKey,
        method: method,
        time: time,
        facility: facility,
      );

      expect(
        rendered,
        startsWith(
          'Idaho - Um cidadão inocente foi executado ${entry.value}. '
          'Rob Hannemann foi declarado morto às 2:14 da tarde ontem '
          'na Instituição Correcional Pendergrass.&r',
        ),
        reason: entry.key,
      );
      expect(rendered, isNot(contains('por por')), reason: entry.key);
      expect(rendered, isNot(contains('por na')), reason: entry.key);
      expect(rendered, isNot(contains('no Instituição')), reason: entry.key);
      expect(rendered, isNot(contains('2: 1 4')), reason: entry.key);
      expect(rendered, isNot(contains(' AM ')), reason: entry.key);
      expect(rendered, isNot(contains(' PM ')), reason: entry.key);
      expect(rendered, isNot(contains('{')), reason: entry.key);
    }
  });

  test('pt_BR time format stays clean for every generated combination', () {
    final cleanTime = RegExp(r'^\d{1,2}:\d{2} (?:da manhã|da tarde)$');
    final embeddedDigits = RegExp(r'\d\s*:\s+\d|\d\s+\d');

    for (var hour = 1; hour <= 12; hour++) {
      for (var tens = 0; tens <= 5; tens++) {
        for (var ones = 0; ones <= 9; ones++) {
          for (final period in const ['AM', 'PM']) {
            final rendered = LcsI18n.processString(
              '{hour}:{tens}{ones} {period}',
              {
                'hour': hour,
                'tens': tens,
                'ones': ones,
                'period': LcsI18n.tr(period),
              },
            );
            final expectedPeriod = period == 'AM' ? 'da manhã' : 'da tarde';
            final expected = '$hour:$tens$ones $expectedPeriod';
            final reason = '$hour:$tens$ones $period';

            expect(rendered, expected, reason: reason);
            expect(rendered, matches(cleanTime), reason: reason);
            expect(rendered, isNot(contains(embeddedDigits)), reason: reason);
          }
        }
      }
    }
  });

  test(
    'pt_BR generated JUSTIÇA MORTA articles cover all methods and fixed phrases',
    () {
      final story = NewsStory.unpublished(NewsStories.majorEvent)
        ..publication = Publication.herald;
      final openingPattern = RegExp(
        r'^(.+?) - Um cidadão inocente foi executado (.+?)\. '
        r'(.+) foi declarado morto às (.+?) ontem '
        r'na (Instituição Correcional .+)\.$',
      );
      final cleanTime = RegExp(
        r'^(?:[1-9]|1[0-2]):[0-5][0-9] (?:da manhã|da tarde)$',
      );
      final embeddedDigits = RegExp(r'\d\s*:\s+\d|\d\s+\d');
      final observedMethods = <String>{};
      final observedFacilities = <String>{};
      final observedTimes = <String>{};
      final alignments = <(DeepAlignment, int)>[
        (DeepAlignment.archConservative, 500),
        (DeepAlignment.conservative, 400),
        (DeepAlignment.moderate, 100),
      ];

      for (final (alignment, maxSeeds) in alignments) {
        if (observedMethods.length == _ptBrMethodsBySource.length) break;
        laws[Law.deathPenalty] = alignment;
        for (
          var seed = 1;
          seed <= maxSeeds &&
              observedMethods.length < _ptBrMethodsBySource.length;
          seed++
        ) {
          reseedRNG(seed: seed);
          final content = generateMajorEventContent(
            View.deathPenalty,
            true,
            story,
          );
          final body = content.storyText!;
          final opening = body.split('&r').first;
          final match = openingPattern.firstMatch(opening);
          final reason = '$alignment seed $seed: $opening';

          expect(content.headline, 'JUSTICE DEAD', reason: reason);
          expect(match, isNotNull, reason: reason);
          final method = match!.group(2)!;
          final time = match.group(4)!;
          final facility = match.group(5)!;

          expect(_ptBrMethodsBySource.values, contains(method), reason: reason);
          expect(
            facility,
            startsWith('Instituição Correcional '),
            reason: reason,
          );
          expect(opening, contains('ontem na $facility.'), reason: reason);
          expect(opening, isNot(contains('por por')), reason: reason);
          expect(opening, isNot(contains('por na')), reason: reason);
          expect(opening, isNot(contains('no Instituição')), reason: reason);
          expect(time, matches(cleanTime), reason: reason);
          expect(time, isNot(contains(embeddedDigits)), reason: reason);
          expect(body, isNot(contains('{')), reason: reason);

          observedMethods.add(method);
          observedFacilities.add(facility);
          observedTimes.add(time);
        }
      }

      expect(observedMethods, containsAll(_ptBrMethodsBySource.values));
      expect(observedMethods, hasLength(_ptBrMethodsBySource.length));
      expect(observedFacilities, isNotEmpty);
      expect(observedTimes, isNotEmpty);
    },
  );

  test('English JUSTICE DEAD sentence is unchanged', () async {
    for (final key in _ptBrMethodsBySource.keys) {
      expect(englishCatalog[key], key, reason: key);
    }
    expect(
      englishCatalog['{hour}:{tens}{ones} {period}'],
      '{hour}:{tens}{ones} {period}',
    );

    await LcsI18n.setLocale('en_US');
    final facility = LcsI18n.processString('{name} Correctional Facility', {
      'name': 'Pendergrass',
    });
    final time = LcsI18n.processString('{hour}:{tens}{ones} {period}', {
      'hour': 2,
      'tens': 1,
      'ones': 4,
      'period': LcsI18n.tr('PM'),
    });
    final rendered = _renderDeathPenaltyArticle(
      sourceTemplateKey,
      method: LcsI18n.tr('by lethal injection'),
      time: time,
      facility: facility,
    );

    expect(
      rendered,
      startsWith(
        'Idaho - An innocent citizen has been put to death by lethal '
        'injection.  Rob Hannemann was pronounced dead at 2:14 PM yesterday '
        'at the Pendergrass Correctional Facility.&r',
      ),
    );
    expect(rendered, isNot(contains('executado')));
    expect(rendered, isNot(contains('Instituição')));
    expect(rendered, isNot(contains('{')));
  });
}
