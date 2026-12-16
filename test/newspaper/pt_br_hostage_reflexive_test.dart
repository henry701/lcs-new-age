import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/display_news.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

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

String _screenTextFrom(int startY) => [
  for (var y = startY; y < console.height; y++)
    console.buffer[y].map((character) => character.glyph).join(),
].join(' ');

String _normalize(String text) =>
    text.replaceAll('&r', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

List<int> _fullWidthStart() => List.filled(25, 1);
List<int> _fullWidthEnd() => List.filled(25, 78);

NewsStory _hostageStory() => NewsStory.unpublished(NewsStories.majorEvent)
  ..publication = Publication.herald
  ..view = View.prisons
  ..liberalSpin = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final englishCatalog = _loadLocaleCatalog('en_US');
  final sourceTemplateKey = englishCatalog.keys.singleWhere(
    (key) => key.startsWith('{city} - The hostage crisis at the {prisonName}'),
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
    console.injectedKeys.clear();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  test(
    'pt_BR hostage template renders gender-inclusive reflexive phrasing',
    () {
      final killedGuard = LcsI18n.tr("killed the guard");
      final beatenToDeath = LcsI18n.tr('beaten to death');
      final quote = LcsI18n.tr(
        "Why the f*ck am I talkin' to you?  I'd rather kill this pig.",
      );

      for (final pronoun in const ['ele mesmo', 'ela mesma']) {
        for (final rapist in const ['estuprador', '[agressor sexual]']) {
          for (final guardPossessive in const ['dele', 'dela']) {
            final rendered = LcsI18n.processString(sourceTemplateKey, {
              'city': 'Arlington',
              'prisonName': 'Franken',
              'guardPossessive': guardPossessive,
              'rapist': rapist,
              'perpFullName': 'Phil Straley',
              'guardFullName': 'Herb Mathewson',
              'perpPronounSelf': pronoun,
              'days': '19',
              'imKillingThisPig': quote,
              'perpLast': 'Straley',
              'killedTheGuard': killedGuard,
              'beatenToDeath': beatenToDeath,
            });

            final reason = '$pronoun / $rapist / $guardPossessive';
            expect(
              rendered,
              isNot(contains('trancando ele mesmo')),
              reason: reason,
            );
            expect(
              rendered,
              isNot(contains('trancando ela mesma')),
              reason: reason,
            );
            expect(
              rendered,
              contains(
                'e, $pronoun, se barricou com o guarda em uma torre da prisão, '
                'trancando-se lá dentro.',
              ),
              reason: reason,
            );
            expect(rendered, isNot(contains('trancando-se lá dentro com')));
            expect(rendered, isNot(contains('{')), reason: reason);
            expect(rendered, isNot(contains('hostage crisis')), reason: reason);

            final paragraphs = rendered
                .split('&r')
                .map((paragraph) => paragraph.trim())
                .where((paragraph) => paragraph.isNotEmpty)
                .toList();
            expect(paragraphs, hasLength(3), reason: reason);
            expect(paragraphs[0], contains('Arlington'));
            expect(paragraphs[0], contains('Franken'));
            expect(paragraphs[0], contains(guardPossessive));
            expect(paragraphs[1], contains(rapist));
            expect(paragraphs[1], contains('Phil Straley'));
            expect(paragraphs[1], contains('Herb Mathewson'));
            expect(paragraphs[1], contains('trancando-se lá dentro'));
            expect(paragraphs[1], contains('19 dias'));
            expect(paragraphs[1], contains('Phil Straley'));
            expect(paragraphs[1], contains(quote));
            expect(paragraphs[2], contains('Straley'));
            expect(paragraphs[2], contains(killedGuard));
            expect(paragraphs[2], contains(beatenToDeath));
            expect(paragraphs[2], contains('resistia à prisão'));
          }
        }
      }
    },
  );

  test('pt_BR Cable News hostage story renders full text for male and female '
      'perpetrators within 80 columns', () {
    final seenPronouns = <String>{};
    final seedByPronoun = <String, int>{};

    for (var seed = 1; seed <= 40; seed++) {
      reseedRNG(seed: seed);
      final content = generateMajorEventContent(
        View.prisons,
        false,
        _hostageStory(),
      );
      final text = content.storyText!;
      expect(
        LcsI18n.tr(content.headline),
        equals('REFÉM MORTO'),
        reason: 'seed $seed',
      );
      expect(
        text,
        isNot(contains('trancando ele mesmo')),
        reason: 'seed $seed',
      );
      expect(
        text,
        isNot(contains('trancando ela mesma')),
        reason: 'seed $seed',
      );
      expect(text, contains('trancando-se lá dentro'), reason: 'seed $seed');
      expect(text, isNot(contains('{')), reason: 'seed $seed');
      for (final pronoun in const ['ele mesmo', 'ela mesma']) {
        if (text.contains('e, $pronoun, se barricou')) {
          seenPronouns.add(pronoun);
          seedByPronoun.putIfAbsent(pronoun, () => seed);
        }
      }
    }
    expect(seenPronouns, containsAll(['ele mesmo', 'ela mesma']));

    for (final entry in seedByPronoun.entries) {
      final seed = entry.value;
      erase();
      final story = _hostageStory();
      reseedRNG(seed: seed);
      final expected = generateMajorEventContent(
        View.prisons,
        false,
        story,
      ).storyText!;
      reseedRNG(seed: seed);

      final pager = NewsStoryPager();
      displayMajorEventStory(
        story,
        _fullWidthStart(),
        _fullWidthEnd(),
        pager: pager,
      );

      expect(story.headline, equals('REFÉM MORTO'));
      expect(pager.pageCount, greaterThanOrEqualTo(1));
      final collected = StringBuffer(_screenTextFrom(11));
      while (pager.hasNextPage) {
        pager.nextPage();
        collected.write(' ${_screenTextFrom(11)}');
      }
      final visible = _normalize(collected.toString());
      expect(
        visible,
        contains(_normalize(expected)),
        reason: 'seed $seed (${entry.key})',
      );
      expect(visible, contains('trancando-se lá dentro'));
      expect(visible, isNot(contains('trancando ele mesmo')));
      expect(visible, isNot(contains('trancando ela mesma')));
      expect(visible, isNot(contains('{')));
      expect(console.width, equals(80));
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
      for (var y = 11; y < console.height; y++) {
        expect(console.buffer[y][0].glyph, equals(' '), reason: 'row $y');
        expect(
          console.buffer[y][console.width - 1].glyph,
          equals(' '),
          reason: 'row $y',
        );
      }
    }
  });

  test(
    'en_US hostage story keeps the original English reflexive template',
    () async {
      await LcsI18n.setLocale('en_US');
      expect(LcsI18n.tr(sourceTemplateKey), equals(sourceTemplateKey));

      final rendered = LcsI18n.processString(sourceTemplateKey, {
        'city': 'Arlington',
        'prisonName': 'Franken',
        'guardPossessive': 'his',
        'rapist': 'rapist',
        'perpFullName': 'Phil Straley',
        'guardFullName': 'Herb Mathewson',
        'perpPronounSelf': 'himself',
        'days': '19',
        'imKillingThisPig': 'Why?',
        'perpLast': 'Straley',
        'killedTheGuard': 'killed the guard',
        'beatenToDeath': 'beaten to death',
      });
      expect(
        rendered,
        contains(
          'convicted rapist Phil Straley, an inmate at Franken, overpowered '
          'Herb Mathewson and barricaded himself with the guard in a prison '
          'tower.',
        ),
      );
      expect(rendered, isNot(contains('trancando-se')));

      reseedRNG(seed: 1);
      final content = generateMajorEventContent(
        View.prisons,
        false,
        _hostageStory(),
      );
      expect(content.headline, equals('HOSTAGE SLAIN'));
      expect(
        content.storyText,
        contains(
          RegExp(
            r'barricaded (?:himself|herself) with the guard in a prison tower\.',
          ),
        ),
      );
      expect(content.storyText, isNot(contains('trancando-se lá dentro')));
    },
  );
}
