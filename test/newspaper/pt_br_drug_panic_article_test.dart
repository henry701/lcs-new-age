import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

const _consequenceTranslations = <String, String>{
  'instantly die': 'morrer instantaneamente',
  'become a drug addict': 'virar viciado em drogas',
  'get arrested': 'ser preso',
  'start hallucinating': 'começar a alucinar',
  'get punched in the face by God': 'levar um soco na cara de Deus',
  'smell like a funky funk': 'cheirar a um funk estranho',
  'develop mental health issues': 'desenvolver problemas de saúde mental',
  'be completely emasculated': 'ser completamente castrado',
  'lose your job': 'perder seu emprego',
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

Map<String, dynamic> _articleParams({
  required String consequence,
  required String drug,
  required String hell,
  required String addendum,
}) => {
  'city': 'Springfield, IL',
  'drugExpert': 'Marta Silva',
  'drug': drug,
  'consequence': consequence,
  'influencer': 'Melissa Mifune',
  'hell': hell,
  'addendum': addendum,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final englishCatalog = _loadLocaleCatalog('en_US');
  final portugueseCatalog = _loadLocaleCatalog('pt_BR');
  final sourceTemplateKey = englishCatalog.keys.singleWhere(
    (key) => key.startsWith(
      '{city} - Chaos erupted online after self-proclaimed drug expert',
    ),
  );

  setUpAll(() async {
    await ensureGameDataLoaded();
    await loadCpcGraphics();
  });

  setUp(() async {
    gameState = GameState();
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  test('pt_BR drug-panic consequences are all infinitives', () {
    for (final entry in _consequenceTranslations.entries) {
      expect(portugueseCatalog[entry.key], entry.value, reason: entry.key);
      expect(
        entry.value.split(' ').first,
        matches(RegExp(r'(ar|er|ir)$')),
        reason: entry.key,
      );
    }
    expect(
      portugueseCatalog['smell like a funky funk'],
      isNot(equals('cheiram a um funk estranho')),
    );

    final template = portugueseCatalog[sourceTemplateKey]!;
    expect(
      template,
      contains(
        'toda pessoa que chegar a menos de dois metros de {drug} '
        'vai {consequence}.',
      ),
    );
  });

  test('pt_BR drug-panic article renders every consequence after vai', () {
    for (final entry in _consequenceTranslations.entries) {
      final consequence = entry.value;
      final rendered = LcsI18n.processString(
        sourceTemplateKey,
        _articleParams(
          consequence: consequence,
          drug: 'maconha',
          hell: 'caramba',
          addendum: 'tchau, fui.',
        ),
      );

      expect(
        rendered,
        contains(
          'toda pessoa que chegar a menos de dois metros de maconha '
          'vai $consequence.',
        ),
        reason: entry.key,
      );
      expect(rendered, isNot(contains('vai cheiram')), reason: entry.key);
      expect(rendered, isNot(contains('{')), reason: entry.key);
      expect('&r'.allMatches(rendered).length, 3, reason: entry.key);
    }
  });

  test(
    'pt_BR generated drug-panic articles cover every consequence safely',
    () {
      final story = NewsStory.unpublished(NewsStories.majorEvent)
        ..publication = Publication.herald;
      final consequencePattern = RegExp(
        r'toda pessoa que chegar a menos de dois metros de [^"\n]+ '
        r'vai ([^.".]+)\.',
      );
      final seedsByConsequence = <String, int>{};

      for (var seed = 1; seed <= 300; seed++) {
        reseedRNG(seed: seed);
        final body = generateMajorEventContent(
          View.drugs,
          false,
          story,
        ).storyText!;

        final match = consequencePattern.firstMatch(body);
        expect(match, isNotNull, reason: 'seed $seed: $body');
        final consequence = match!.group(1)!;
        expect(
          _consequenceTranslations.values,
          contains(consequence),
          reason: 'seed $seed: $body',
        );
        expect(body, contains('vai $consequence.'), reason: 'seed $seed');
        expect(body, isNot(contains('vai cheiram')), reason: 'seed $seed');
        expect(body, isNot(contains('{')), reason: 'seed $seed');

        seedsByConsequence.putIfAbsent(consequence, () => seed);
        if (seedsByConsequence.length == _consequenceTranslations.length) {
          break;
        }
      }

      expect(
        seedsByConsequence.keys,
        containsAll(_consequenceTranslations.values),
      );

      for (final entry in seedsByConsequence.entries) {
        final renderedStory = NewsStory.unpublished(NewsStories.majorEvent)
          ..publication = Publication.herald
          ..view = View.drugs
          ..liberalSpin = false;
        reseedRNG(seed: entry.value);
        displayMajorEventStory(
          renderedStory,
          List<int>.filled(25, 1),
          List<int>.filled(25, 78),
        );

        expect(
          renderedStory.body,
          contains('vai ${entry.key}.'),
          reason: 'seed ${entry.value}: ${entry.key}',
        );
        expect(
          console.buffer.every((row) => row.length == 80),
          isTrue,
          reason: 'seed ${entry.value}: ${entry.key}',
        );
        erase();
      }
    },
  );

  test('English drug-panic article keeps original wording', () async {
    for (final key in _consequenceTranslations.keys) {
      expect(englishCatalog[key], key, reason: key);
    }

    await LcsI18n.setLocale('en_US');
    for (final key in _consequenceTranslations.keys) {
      final rendered = LcsI18n.processString(
        sourceTemplateKey,
        _articleParams(
          consequence: key,
          drug: 'marijuana',
          hell: 'hell',
          addendum: 'ciao, I\'m out.',
        ),
      );
      expect(
        rendered,
        contains(
          'every single person who comes within a six-foot radius of '
          'marijuana will $key.',
        ),
        reason: key,
      );
      expect(rendered, isNot(contains('vai ')), reason: key);
      expect(rendered, isNot(contains('{')), reason: key);
    }

    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = Publication.herald;
    reseedRNG(seed: 1);
    final body = generateMajorEventContent(View.drugs, false, story).storyText!;
    final escapedKeys = _consequenceTranslations.keys
        .map(RegExp.escape)
        .join('|');
    expect(
      body,
      matches(
        RegExp(
          'every single person who comes within a six-foot radius of '
          '[^"]+ will (?:$escapedKeys)\\.',
        ),
      ),
    );
    expect(body, isNot(contains('vai ')));
  });
}
