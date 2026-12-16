import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/constitution.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LcsI18n.reset();
    gameState = GameState();
    gameState.politics.publicOpinion.updateAll((_, _) => 0);
    reseedRNG(seed: 1);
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
      staleSuffix: 'ção nos estados.',
    ),
    (
      locale: 'en_US',
      expected: 'Press any key to reflect on what has happened.',
      staleSuffix: 'State votes unfold.',
    ),
  ]) {
    test(
      '${testCase.locale} rejected term-limits amendment clears row 24 prompt',
      () async {
        await LcsI18n.initialize(testCase.locale);
        console.injectKey('x');
        console.injectKey('c');
        console.injectKey('x');
        console.injectKey('x');

        await tryToPassTermLimits();

        expect(_consoleLine(23), equals(LcsI18n.tr('AMENDMENT REJECTED.')));
        final promptRow = _consoleLine(24);
        expect(promptRow, equals(testCase.expected));
        expect(promptRow, isNot(contains(testCase.staleSuffix)));
        expect(promptRow.length, lessThanOrEqualTo(console.width));
      },
    );
  }
}
