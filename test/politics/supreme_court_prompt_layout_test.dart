import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/supreme_court.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LcsI18n.reset();
    gameState = GameState();
    reseedRNG(seed: 0);
    console.injectedKeys.clear();
    console.lastKey = null;
    console.flush = () {};
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    console.flush = () {};
    LcsI18n.reset();
    erase();
  });

  for (final testCase in [
    (
      locale: 'pt_BR',
      expected: 'Pressione qualquer tecla para refletir sobre o que aconteceu.',
    ),
    (
      locale: 'en_US',
      expected: 'Press any key to reflect on what has happened.',
    ),
  ]) {
    test(
      '${testCase.locale} Supreme Court decisions prompt clears stale row 24',
      () async {
        await LcsI18n.initialize(testCase.locale);
        console.injectKey('x');
        console.injectKey('x');
        console.injectKey('x');

        final decisions = supremeCourt();
        var promptRow = _consoleLine(23);
        for (var attempt = 0; attempt < 500; attempt++) {
          promptRow = _consoleLine(23);
          if (promptRow.startsWith(testCase.expected)) break;
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }

        try {
          expect(promptRow, equals(testCase.expected));
          expect(promptRow, isNot(endsWith('..')));
          expect(promptRow.length, lessThanOrEqualTo(console.width));
        } finally {
          cantSeeReason = CantSeeReason.other;
          console.injectKey('x');
          await decisions;
        }
      },
    );
  }
}
