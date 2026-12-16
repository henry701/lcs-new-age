import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/elections.dart';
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
      initialPrompt:
          'Pressione qualquer tecla para acompanhar o desenrolar das eleições.',
      expected: 'Pressione qualquer tecla para refletir sobre o que aconteceu.',
      staleSuffix: 'ições.',
    ),
    (
      locale: 'en_US',
      initialPrompt: 'Press any key to watch the elections unfold.',
      expected: 'Press any key to reflect on what has happened.',
      staleSuffix: 'unfold.',
    ),
  ]) {
    test(
      '${testCase.locale} ballot measures final prompt clears stale row 24',
      () async {
        await LcsI18n.initialize(testCase.locale);
        expect(console.width, equals(80));
        console.injectKey('x');
        console.injectKey('x');
        console.injectKey('x');
        console.injectKey('x');

        final measures = ballotMeasures();
        var initialPromptRow = _consoleLine(23);
        for (var attempt = 0; attempt < 200; attempt++) {
          initialPromptRow = _consoleLine(23);
          if (initialPromptRow.startsWith(testCase.initialPrompt)) break;
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }

        expect(initialPromptRow, equals(testCase.initialPrompt));

        await measures;

        final promptRow = _consoleLine(23);
        expect(promptRow, equals(testCase.expected));
        expect(promptRow, isNot(contains(testCase.staleSuffix)));
        expect(promptRow.length, lessThanOrEqualTo(console.width));
        expect(_consoleLine(24), isEmpty);
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );
  }
}
