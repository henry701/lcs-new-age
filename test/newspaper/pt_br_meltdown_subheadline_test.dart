import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console_char.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/utils/colors.dart';

import '../test_support.dart';

const _englishSubheadline =
    'A nuclear power plant suffers a catastrophic meltdown.';
const _portugueseSubheadline =
    'Uma usina nuclear sofre um colapso catastrófico.';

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

String _consoleText(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trim();

String _screenText() =>
    [for (var y = 0; y < console.height; y++) _consoleText(y)].join('\n');

List<int> _storyRanges(int value) => List<int>.filled(25, value);

NewsStory _meltdownStory() => NewsStory.unpublished(NewsStories.majorEvent)
  ..publication = Publication.herald
  ..view = View.nuclearPower
  ..liberalSpin = true;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await ensureGameDataLoaded();
    await loadCpcGraphics();
  });

  setUp(() async {
    gameState = GameState()..date = DateTime(2074, 12, 15);
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  test(
    'pt_BR MELTDOWN renders the localized caption above the picture',
    () async {
      final story = _meltdownStory();

      displayMajorEventStory(story, _storyRanges(1), _storyRanges(78));

      expect(story.headline, equals('FUSÃO'));
      expect(LcsI18n.tr(_englishSubheadline), equals(_portugueseSubheadline));
      expect(_consoleText(12), equals(_portugueseSubheadline));

      final screen = _screenText();
      expect(screen, contains(_portugueseSubheadline));
      expect(screen, isNot(contains('A nuclear power plant')));
      expect(screen, isNot(contains('catastrophic meltdown')));
      expect(screen, isNot(contains('MELTDOWN')));

      for (var y = 5; y <= 10; y++) {
        expect(_inkRow(y), isNotEmpty, reason: 'headline row $y');
      }
      for (var y = 13; y < console.height; y++) {
        expect(
          _consoleText(y),
          isNot(contains('Uma usina nuclear')),
          reason: 'caption must not overlap the picture at row $y',
        );
      }
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
      expect(console.width, equals(80));
      expect(console.height, equals(25));
    },
  );

  test(
    'en_US MELTDOWN keeps the original English headline and caption',
    () async {
      await LcsI18n.setLocale('en_US');
      final story = _meltdownStory();

      displayMajorEventStory(story, _storyRanges(1), _storyRanges(78));

      expect(story.headline, equals('MELTDOWN'));
      expect(LcsI18n.tr(_englishSubheadline), equals(_englishSubheadline));
      expect(_consoleText(12), equals(_englishSubheadline));

      final screen = _screenText();
      expect(screen, contains(_englishSubheadline));
      expect(screen, isNot(contains(_portugueseSubheadline)));
      expect(screen, isNot(contains('FUSÃO')));
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
    },
  );
}
