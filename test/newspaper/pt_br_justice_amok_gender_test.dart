import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/gender.dart';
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

Map<String, int> _placeholderCounts(String text) {
  final counts = <String, int>{};
  for (final match in RegExp(r'\{(\w+)(?::(\w+))?\}').allMatches(text)) {
    final name = match.group(1)!;
    counts[name] = (counts[name] ?? 0) + 1;
  }
  return counts;
}

String _normalize(String text) =>
    text.replaceAll('&r', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

String _screenTextFrom(int startY) => [
  for (var y = startY; y < console.height; y++)
    console.buffer[y].map((character) => character.glyph).join(),
].join(' ');

List<int> _fullWidthStart() => List.filled(25, 1);
List<int> _fullWidthEnd() => List.filled(25, 78);

NewsStory _justiceStory() => NewsStory.unpublished(NewsStories.majorEvent)
  ..publication = Publication.herald
  ..view = View.justices
  ..liberalSpin = false;

const _femalePhrases = [
  'A condenação da assassina em série confessa Margaret Baldwin foi anulada '
      'ontem pela Justiça Federal.',
  'Dez anos atrás, Baldwin foi condenada pelos agora infames assassinatos de '
      'Brownlee.',
  'Após uma intensa caçada, Baldwin foi encontrada com a arma do crime '
      'coberta pelo sangue das vítimas.',
  'Baldwin confessou e recebeu prisão perpétua, dizendo: "Obrigada por me '
      'salvar de mim mesma. Se eu fosse solta, certamente mataria outra vez."',
];

const _malePhrases = [
  'A condenação do assassino em série confesso Margaret Baldwin foi anulada '
      'ontem pela Justiça Federal.',
  'Dez anos atrás, Baldwin foi condenado pelos agora infames assassinatos de '
      'Brownlee.',
  'Após uma intensa caçada, Baldwin foi encontrado com a arma do crime '
      'coberta pelo sangue das vítimas.',
  'Baldwin confessou e recebeu prisão perpétua, dizendo: "Obrigado por me '
      'salvar de mim mesmo. Se eu fosse solto, certamente mataria outra vez."',
];

const _nonbinaryPhrases = [
  'A condenação da assassine em série confesse Margaret Baldwin foi anulada '
      'ontem pela Justiça Federal.',
  'Dez anos atrás, Baldwin foi condenade pelos agora infames assassinatos de '
      'Brownlee.',
  'Após uma intensa caçada, Baldwin foi encontrade com a arma do crime '
      'coberta pelo sangue das vítimas.',
  'Baldwin confessou e recebeu prisão perpétua, dizendo: "Obrigade por me '
      'salvar de mim mesme. Se eu fosse solte, certamente mataria outra vez."',
];

Map<String, String> _directParams() => {
  'city': 'Springfield, IL',
  'serialKiller': 'Margaret Baldwin',
  'judge': 'Dinesh Sommer',
  'judgePossessive': 'dele',
  'judgeReason':
      'crença de que os crimes foram uma vasta conspiração de direita',
  'serialKillerLast': 'Baldwin',
  'judgeLast': 'Sommer',
  'slayingName': 'Brownlee',
};

int _findGeneratedSeed({required bool female}) {
  final marker = female
      ? 'A condenação da assassina em série confessa '
      : 'A condenação do assassino em série confesso ';
  for (var seed = 1; seed <= 500; seed++) {
    reseedRNG(seed: seed);
    final storyText = generateMajorEventContent(
      View.justices,
      false,
      _justiceStory(),
    ).storyText!;
    if (storyText.contains(marker)) return seed;
  }
  fail('No ${female ? 'female' : 'male'} JUSTICE AMOK article found');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final englishCatalog = _loadLocaleCatalog('en_US');
  final portugueseCatalog = _loadLocaleCatalog('pt_BR');
  final sourceTemplate = englishCatalog.keys.singleWhere(
    (key) =>
        key.startsWith(
          '{city} - The conviction of confessed serial killer {serialKiller}',
        ) &&
        !key.endsWith('(male)') &&
        !key.endsWith('(female)') &&
        !key.endsWith('(nonbinary)'),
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
    LcsI18n.reset();
    erase();
  });

  test('pt_BR JUSTICE AMOK catalog variants preserve every placeholder', () {
    final sourceCounts = _placeholderCounts(sourceTemplate);
    for (final variant in const ['male', 'female', 'nonbinary']) {
      final key = '$sourceTemplate ($variant)';
      final translation = portugueseCatalog[key];
      expect(translation, isNotNull, reason: 'missing $key');
      expect(
        _placeholderCounts(translation!),
        sourceCounts,
        reason: 'placeholder mismatch for $key',
      );
    }
  });

  test('pt_BR JUSTICE AMOK inflects the serial killer by gender', () {
    final male = LcsI18n.processStringGendered(
      sourceTemplate,
      _directParams(),
      gender: Gender.male,
    );
    for (final phrase in _malePhrases) {
      expect(male, contains(phrase));
    }
    expect(male, contains('na opinião dele'));
    expect(male, isNot(contains('assassina em série')));
    expect(male, isNot(contains('condenada')));
    expect(male, isNot(contains('encontrada')));
    expect(male, isNot(contains('Obrigada')));
    expect(male, isNot(contains('mim mesma')));
    expect(male, isNot(contains('solta')));
    expect(male, isNot(contains('{')));
    expect(male, isNot(contains('}')));

    final female = LcsI18n.processStringGendered(
      sourceTemplate,
      _directParams(),
      gender: Gender.female,
    );
    for (final phrase in _femalePhrases) {
      expect(female, contains(phrase));
    }
    expect(female, contains('na opinião dele'));
    expect(female, isNot(contains('assassino em série')));
    expect(female, isNot(contains('confesso ')));
    expect(female, isNot(contains('foi condenado')));
    expect(female, isNot(contains('foi encontrado')));
    expect(female, isNot(contains('Obrigado')));
    expect(female, isNot(contains('mim mesmo')));
    expect(female, isNot(contains('solto')));
    expect(female, isNot(contains('{')));
    expect(female, isNot(contains('}')));

    final nonbinary = LcsI18n.processStringGendered(
      sourceTemplate,
      _directParams(),
      gender: Gender.nonbinary,
    );
    for (final phrase in _nonbinaryPhrases) {
      expect(nonbinary, contains(phrase));
    }
    expect(nonbinary, isNot(matches(RegExp(r'\bassassino\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bassassina\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bconfesso\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bcondenado\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bcondenada\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bencontrado\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bencontrada\b'))));
    expect(nonbinary, isNot(contains('Obrigado')));
    expect(nonbinary, isNot(contains('Obrigada')));
    expect(nonbinary, isNot(contains('mim mesmo')));
    expect(nonbinary, isNot(contains('mim mesma')));
    expect(nonbinary, isNot(matches(RegExp(r'\bsolto\b'))));
    expect(nonbinary, isNot(matches(RegExp(r'\bsolta\b'))));
    expect(nonbinary, isNot(contains('{')));
    expect(nonbinary, isNot(contains('}')));
  });

  test(
    'pt_BR generated JUSTICE AMOK articles agree with the killer gender',
    () {
      for (final female in const [false, true]) {
        final seed = _findGeneratedSeed(female: female);
        reseedRNG(seed: seed);
        final text = generateMajorEventContent(
          View.justices,
          false,
          _justiceStory(),
        ).storyText!;

        expect(text, isNot(contains('{')));
        expect(text, isNot(contains('}')));
        expect(text, matches(RegExp('na opinião (dele|dela)')));
        if (female) {
          expect(
            text,
            contains('A condenação da assassina em série confessa '),
          );
          expect(
            text,
            contains(' foi condenada pelos agora infames assassinatos de '),
          );
          expect(
            text,
            contains(
              ' foi encontrada com a arma do crime coberta pelo sangue das '
              'vítimas.',
            ),
          );
          expect(
            text,
            contains(
              '"Obrigada por me salvar de mim mesma. Se eu fosse solta, '
              'certamente mataria outra vez."',
            ),
          );
          expect(text, isNot(contains('assassino em série')));
          expect(text, isNot(contains('confesso ')));
          expect(text, isNot(contains('foi condenado')));
          expect(text, isNot(contains('foi encontrado')));
          expect(text, isNot(contains('Obrigado')));
          expect(text, isNot(contains('mim mesmo')));
          expect(text, isNot(contains('solto')));
        } else {
          expect(
            text,
            contains('A condenação do assassino em série confesso '),
          );
          expect(
            text,
            contains(' foi condenado pelos agora infames assassinatos de '),
          );
          expect(
            text,
            contains(
              ' foi encontrado com a arma do crime coberta pelo sangue das '
              'vítimas.',
            ),
          );
          expect(
            text,
            contains(
              '"Obrigado por me salvar de mim mesmo. Se eu fosse solto, '
              'certamente mataria outra vez."',
            ),
          );
          expect(text, isNot(contains('assassina em série')));
          expect(text, isNot(contains('condenada')));
          expect(text, isNot(contains('encontrada')));
          expect(text, isNot(contains('Obrigada')));
          expect(text, isNot(contains('mim mesma')));
          expect(text, isNot(contains('solta')));
        }
      }
    },
  );

  test(
    'pt_BR JUSTICE AMOK paginates all killer gender variants within 80 cols',
    () {
      for (final female in const [false, true]) {
        final seed = _findGeneratedSeed(female: female);
        erase();
        final story = _justiceStory();
        reseedRNG(seed: seed);
        final expected = generateMajorEventContent(
          View.justices,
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

        expect(story.headline, equals('JUSTIÇA FORA DE SI'));
        final collected = StringBuffer(_screenTextFrom(11));
        while (pager.hasNextPage) {
          pager.nextPage();
          collected.write(' ${_screenTextFrom(11)}');
        }
        final visible = _normalize(collected.toString());
        expect(visible, contains(_normalize(expected)));
        expect(visible, contains(female ? 'assassina' : 'assassino'));
        expect(visible, isNot(contains('{')));
        expect(console.width, equals(80));
        expect(
          console.buffer.every((row) => row.length == console.width),
          isTrue,
        );
      }

      erase();
      final nonbinary = LcsI18n.processStringGendered(
        sourceTemplate,
        _directParams(),
        gender: Gender.nonbinary,
      );
      final pager = NewsStoryPager();
      displayNewsStory(
        nonbinary,
        _fullWidthStart(),
        _fullWidthEnd(),
        11,
        null,
        false,
        pager,
      );
      final collected = StringBuffer(_screenTextFrom(11));
      while (pager.hasNextPage) {
        pager.nextPage();
        collected.write(' ${_screenTextFrom(11)}');
      }
      final visible = _normalize(collected.toString());
      expect(visible, contains(_normalize(nonbinary)));
      expect(visible, contains('assassine'));
      expect(visible, isNot(contains('{')));
      expect(console.width, equals(80));
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
    },
  );

  test('English JUSTICE AMOK wording is unchanged for every gender', () async {
    await LcsI18n.setLocale('en_US');
    final reference = LcsI18n.processString(sourceTemplate, _directParams());
    for (final gender in const [Gender.male, Gender.female, Gender.nonbinary]) {
      final rendered = LcsI18n.processStringGendered(
        sourceTemplate,
        _directParams(),
        gender: gender,
      );
      expect(rendered, equals(reference));
      expect(
        rendered,
        contains(
          'Springfield, IL - The conviction of confessed serial killer '
          'Margaret Baldwin was overturned by a federal judge yesterday.',
        ),
      );
      expect(
        rendered,
        contains(
          'Baldwin was convicted of the now-infamous Brownlee slayings.',
        ),
      );
      expect(
        rendered,
        contains(
          'Baldwin was found with the murder weapon covered in the victims\' '
          'blood.',
        ),
      );
      expect(
        rendered,
        contains(
          'Thank you for saving me from myself.  If I were to be released, I '
          'would surely kill again.',
        ),
      );
      expect(rendered, isNot(contains('assassina')));
      expect(rendered, isNot(contains('(male)')));
      expect(rendered, isNot(contains('(female)')));
      expect(rendered, isNot(contains('(nonbinary)')));
      expect(rendered, isNot(contains('{')));
    }
  });
}
