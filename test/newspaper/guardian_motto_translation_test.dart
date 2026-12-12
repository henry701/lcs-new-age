import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/layout.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';

String line(int y) => console.buffer[y].map((cell) => cell.glyph).join();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadCpcGraphics);
  setUp(() {
    gameState = GameState()..date = DateTime(2023, DateTime.january, 3);
    erase();
  });
  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  for (final entry in {
    'pt_BR': ['A VERDADE', 'É SEMPRE', 'LIVRE'],
    'en_US': ['THE TRUTH', 'IS ALWAYS', 'FREE'],
  }.entries) {
    test('Guardian motto fits and is localized in ${entry.key}', () async {
      await LcsI18n.initialize(entry.key);
      final story = NewsStory()
        ..publication = Publication.liberalGuardian
        ..page = 1
        ..guardianpage = 1;
      preparePage(story, true);
      for (var i = 0; i < entry.value.length; i++) {
        final row = line(i + 1);
        expect(row.length, 80);
        expect(row.substring(70).trim(), entry.value[i]);
      }
    });
  }
}
