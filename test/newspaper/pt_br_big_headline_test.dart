import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console_char.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/display_news.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/utils/colors.dart';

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

List<String> _inkRows(int startY, int count) => [
  for (var y = startY; y < startY + count; y++) _inkRow(y),
];

String _consoleText(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trim();

List<int> _storyRanges(int value) => List<int>.filled(25, value);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadCpcGraphics);

  setUp(() async {
    gameState = GameState()..date = DateTime(2074, 8, 9);
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  test('Portuguese big-font picture headline renders APELO DA CRIANÇA in full', () async {
    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = Publication.herald
      ..view = View.sweatshops
      ..liberalSpin = true;

    displayMajorEventStory(story, _storyRanges(1), _storyRanges(78));

    expect(story.headline, equals('APELO DA CRIANÇA'));
    expect(story.newspaperPhotoId, equals(pictureTshirtWithPleaForHelp));
    expect(
      _inkRows(5, 6),
      equals(const [
        '  ▄▀▀▄ █▀▀▄ █▀▀▀ █    ▄▀▀▄    █▀▄  ▄▀▀▄    ▄▀▀▄ █▀▀▄ ▀▀▀▀ ▄▀▀▄ █  █ ▄▀▀▄ ▄▀▀▄',
        '  █  █ █  █ █    █    █  █    █  █ █  █    █    █  █      █  █ ██ █ █    █  █',
        '  █▄▄█ █▀▀  █▀   █    █  █    █  █ █▄▄█    █    █▀▀▄      █▄▄█ █  █ █    █▄▄█',
        '  █  █ █    █    █    █  █    █  █ █  █    █    █  █      █  █ █ ██ █    █  █',
        '  █  █ █    █▄▄▄ █▄▄▄ ▀▄▄▀    █▄▀  █  █    ▀▄▄▀ █  █ ▄▄▄▄ █  █ █  █ ▀▄▄▀ █  █',
        '                                                                      █',
      ]),
    );
    for (var y = 5; y <= 10; y++) {
      expect(_inkRow(y).length, lessThanOrEqualTo(console.width));
    }
    expect(console.buffer.every((row) => row.length == console.width), isTrue);
  });

  test('Portuguese big-font caption wraps without truncating the ending', () {
    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = Publication.herald
      ..view = View.sweatshops
      ..liberalSpin = true;

    displayMajorEventStory(story, _storyRanges(1), _storyRanges(78));

    const source =
        'A T-shirt in a store is found scrawled with a message from a sweatshop worker.';
    final caption = LcsI18n.tr(source);
    final lines = [_consoleText(11), _consoleText(12)];
    expect(lines.join(' '), equals(caption));
    expect(lines.join(' '), isNot(contains('…')));
    expect(lines[1], endsWith('exploradora.'));
    expect(_consoleText(13), isNot(contains('exploradora.')));
  });

  test('Portuguese JUSTIÇA MORTA keeps its cedilla and final letter', () {
    final story = NewsStory()..publication = Publication.herald;

    final height = displayCenteredNewsFont('JUSTICE DEAD', 5, story);

    expect(story.headline, equals('JUSTIÇA MORTA'));
    expect(height, equals(6));
    expect(
      _inkRows(5, 6),
      equals(const [
        '     ▀█ █   █ ▄▀▀▀▄ ▀▀█▀▀ ▀▀█▀▀ ▄▀▀▀▄ ▄▀▀▀▄    █▌ ▐█ ▄▀▀▀▄ █▀▀▀▄ ▀▀█▀▀ ▄▀▀▀▄',
        '      █ █   █ █▄      █     █   █     █   █    ██ ██ █   █ █   █   █   █   █',
        '      █ █   █  ▀█▄    █     █   █     █▄▄▄█    █▐█▌█ █   █ █▀▀▀▄   █   █▄▄▄█',
        '      █ █   █    ▀█   █     █   █     █   █    █ █ █ █   █ █   █   █   █   █',
        '  ▀▄▄▄▀ ▀▄▄▄▀ ▀▄▄▄▀   █   ▄▄█▄▄ ▀▄▄▄▀ █   █    █   █ ▀▄▄▄▀ █   █   █   █   █',
        '                                  █',
      ]),
    );
    expect(_inkRow(11), isEmpty);
  });

  test(
    'accented vowels keep visible diacritics above unchanged base glyphs',
    () {
      final accentedStory = NewsStory()..publication = Publication.herald;
      final accentedHeight = displayCenteredNewsFont(
        'AÇÃO É ÚTIL',
        5,
        accentedStory,
        noTranslate: true,
      );
      final accentedRows = _inkRows(5, 7);

      erase();
      final plainStory = NewsStory()..publication = Publication.herald;
      final plainHeight = displayCenteredNewsFont(
        'ACAO E UTIL',
        5,
        plainStory,
        noTranslate: true,
      );
      final plainRows = _inkRows(5, 5);

      expect(accentedHeight, equals(7));
      expect(plainHeight, equals(5));
      expect(accentedRows.sublist(1, 6), equals(plainRows));
      expect(accentedRows.first.trim(), isNotEmpty);
      expect(accentedRows.last.trim(), isNotEmpty);

      const accentedCharacters = [
        'Á',
        'À',
        'Â',
        'Ã',
        'Ä',
        'É',
        'Ê',
        'Í',
        'Ó',
        'Ô',
        'Õ',
        'Ú',
        'Ü',
        'Ç',
        'Ñ',
      ];
      for (final character in accentedCharacters) {
        erase();
        final story = NewsStory()..publication = Publication.herald;
        final height = displayCenteredNewsFont(
          character,
          5,
          story,
          noTranslate: true,
        );
        expect(height, equals(6), reason: character);
        final accentRow = character == 'Ç' ? _inkRow(10) : _inkRow(5);
        expect(accentRow.trim(), isNotEmpty, reason: character);
      }
    },
  );

  test("English big-font CHILD'S PLEA rendering and caption stay unchanged", () async {
    await LcsI18n.setLocale('en_US');
    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = Publication.herald
      ..view = View.sweatshops
      ..liberalSpin = true;

    displayMajorEventStory(story, _storyRanges(1), _storyRanges(78));

    expect(story.headline, equals("CHILD'S PLEA"));
    expect(
      _inkRows(5, 7),
      equals(const [
        '      ▄███▄ █   █ █████ █     ████▄ ▀█▀ ▄███▄    ████▄ █     █████ ▄███▄',
        '      █   ▀ █   █   █   █     █   █ ███ █▀ ▀█    █   █ █     █     █   █',
        '      █     █   █   █   █     █   █  ▄█ █▄       █   █ █     █     █   █',
        '      █     █████   █   █     █   █  █▄ ▀███▄    ████▀ █     ████  █████',
        '      █     █   █   █   █     █   █        ▀█    █     █     █     █   █',
        '      █   ▄ █   █   █   █     █   █     █▄ ▄█    █     █     █     █   █',
        '      ▀███▀ █   █ █████ █████ ████▀     ▀███▀    █     █████ █████ █   █',
      ]),
    );
    expect(
      _consoleText(12),
      equals(
        'A T-shirt in a store is found scrawled with a message from a sweatshop worker.',
      ),
    );
    expect(console.buffer.every((row) => row.length == console.width), isTrue);
  });

  test('English JUSTICE DEAD stays on the regular compact font', () async {
    await LcsI18n.setLocale('en_US');
    final story = NewsStory()..publication = Publication.herald;

    final height = displayCenteredNewsFont('JUSTICE DEAD', 5, story);

    expect(story.headline, equals('JUSTICE DEAD'));
    expect(height, equals(5));
    expect(
      _inkRows(5, 5),
      equals(const [
        '        ▀█ █   █ ▄▀▀▀▄ ▀▀█▀▀ ▀▀█▀▀ ▄▀▀▀▄ █▀▀▀▀    █▀▀▄  █▀▀▀▀ ▄▀▀▀▄ █▀▀▄',
        '         █ █   █ █▄      █     █   █     █        █   █ █     █   █ █   █',
        '         █ █   █  ▀█▄    █     █   █     █▀▀      █   █ █▀▀   █▄▄▄█ █   █',
        '         █ █   █    ▀█   █     █   █     █        █   █ █     █   █ █   █',
        '     ▀▄▄▄▀ ▀▄▄▄▀ ▀▄▄▄▀   █   ▄▄█▄▄ ▀▄▄▄▀ █▄▄▄▄    █▄▄▀  █▄▄▄▄ █   █ █▄▄▀',
      ]),
    );
    expect(_inkRow(10), isEmpty);
  });
}
