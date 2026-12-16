import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console_char.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/display_news.dart';
import 'package:lcs_new_age/newspaper/filler.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String _cellInk(ConsoleChar character) {
  if (character.glyph == ' ') {
    if (character.foreground == black && character.background == black) {
      return '█';
    }
    return ' ';
  }
  if (character.glyph == '\u0000') return '█';
  return character.glyph;
}

String _inkRow(int y) => console.buffer[y].map(_cellInk).join().trimRight();

String _screenTextFrom(int startY) => [
  for (var y = startY; y < console.height; y++)
    console.buffer[y].map((character) => character.glyph).join(),
].join(' ');

String _normalize(String text) =>
    text.replaceAll('&r', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

List<int> _fullWidthStart() => List.filled(25, 1);
List<int> _fullWidthEnd() => List.filled(25, 78);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
    'pt_BR ON THE INSIDE renders the complete story within rows 0-24',
    () async {
      final story = NewsStory.unpublished(NewsStories.majorEvent)
        ..publication = Publication.herald
        ..view = View.prisons
        ..liberalSpin = true;
      reseedRNG(seed: 1);
      final expected = generateMajorEventContent(
        View.prisons,
        true,
        story,
      ).storyText!;
      reseedRNG(seed: 1);

      final pager = NewsStoryPager();
      displayMajorEventStory(
        story,
        _fullWidthStart(),
        _fullWidthEnd(),
        pager: pager,
      );

      expect(story.headline, equals('POR DENTRO'));
      for (var y = 5; y <= 9; y++) {
        expect(_inkRow(y), isNotEmpty, reason: 'headline row $y');
      }
      expect(_normalize(_screenTextFrom(11)), equals(_normalize(expected)));
      expect(
        _normalize(_screenTextFrom(11)),
        contains('A resposta nunca importou."'),
      );
      expect(pager.pageCount, equals(1));
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
    },
  );

  test(
    'en_US ON THE INSIDE paginates to the final sentence without losing text',
    () async {
      await LcsI18n.setLocale('en_US');
      final story = NewsStory.unpublished(NewsStories.majorEvent)
        ..publication = Publication.herald
        ..view = View.prisons
        ..liberalSpin = true;
      reseedRNG(seed: 1);
      final expected = generateMajorEventContent(
        View.prisons,
        true,
        story,
      ).storyText!;
      reseedRNG(seed: 1);

      final pager = NewsStoryPager();
      displayMajorEventStory(
        story,
        _fullWidthStart(),
        _fullWidthEnd(),
        pager: pager,
      );

      expect(story.headline, equals('ON THE INSIDE'));
      expect(pager.pageCount, greaterThan(1));
      expect(_screenTextFrom(11), isNot(contains('mattered."')));

      final collected = StringBuffer(_screenTextFrom(11));
      while (pager.hasNextPage) {
        pager.nextPage();
        collected.write(' ${_screenTextFrom(11)}');
      }

      final visible = _normalize(collected.toString());
      expect(visible, contains(_normalize(expected)));
      expect(visible, contains('The answer never mattered."'));
      expect(visible, contains("I didn't ask where we were going."));
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
    },
  );

  test(
    'news pagination keeps filler on the last page instead of paging it',
    () {
      final shortStory =
          '${List.generate(40, (index) => 'palavra$index').join(' ')}&r'
          '${generateFiller(200)}';
      final shortPager = NewsStoryPager();
      displayNewsStory(
        shortStory,
        _fullWidthStart(),
        _fullWidthEnd(),
        0,
        null,
        false,
        shortPager,
      );
      expect(shortPager.pageCount, equals(1));
      expect(_screenTextFrom(0), contains('palavra39'));

      erase();
      final longStory = List.generate(400, (index) => 'token$index').join(' ');
      final longPager = NewsStoryPager();
      displayNewsStory(
        longStory,
        _fullWidthStart(),
        _fullWidthEnd(),
        0,
        null,
        false,
        longPager,
      );
      expect(longPager.pageCount, greaterThan(1));
      expect(_screenTextFrom(0), isNot(contains('token399')));

      final collected = StringBuffer(_screenTextFrom(0));
      while (longPager.hasNextPage) {
        longPager.nextPage();
        collected.write(' ${_screenTextFrom(0)}');
      }
      final visible = _normalize(collected.toString());
      expect(visible, contains('token0 '));
      expect(visible, contains('token399'));

      longPager.previousPage();
      expect(_normalize(_screenTextFrom(0)), isNot(contains('token399')));
      expect(longPager.hasPreviousPage, isFalse);
    },
  );

  testWidgets(
    'displayStory advances through overflow pages with Space and closes on Enter',
    (tester) async {
      await LcsI18n.setLocale('en_US');
      final story = NewsStory.unpublished(NewsStories.majorEvent)
        ..publication = Publication.herald
        ..view = View.prisons
        ..liberalSpin = true;
      reseedRNG(seed: 1);
      console.injectedKeys
        ..clear()
        ..add(' ')
        ..add('Enter');

      await displayStory(story, null);

      expect(console.injectedKeys, isEmpty);
      expect(_screenTextFrom(11), contains('mattered."'));
      expect(
        _screenTextFrom(11),
        isNot(contains('The answer never mattered.')),
      );
    },
  );
}
