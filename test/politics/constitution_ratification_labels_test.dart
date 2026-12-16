import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/constitution.dart';
import 'package:lcs_new_age/politics/states.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

List<String> _snapshot() => [
  for (final row in console.buffer)
    row.map((character) => character.glyph).join(),
];

String _line(List<String> frame, int y) => frame[y].trim();

int _stateRow(int index) => index < 17
    ? 5 + index
    : index < 34
    ? 5 + index - 17
    : 5 + index - 34;

int _stateVoteColumn(int index) => index < 17
    ? 20
    : index < 34
    ? 47
    : 74;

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
      counterPattern: RegExp(r'^\d+ Sim\s+\d+ Não$'),
      stateLabels: const {'Sim', 'Não'},
      rejectedLine: 'EMENDA REJEITADA.',
      promptLine:
          'Pressione qualquer tecla para refletir sobre o que aconteceu.',
      staleEnglish: RegExp(r'\b(Yea|Nay)\b'),
    ),
    (
      locale: 'en_US',
      counterPattern: RegExp(r'^\d+ Yea\s+\d+ Nay$'),
      stateLabels: const {'Yea', 'Nay'},
      rejectedLine: 'AMENDMENT REJECTED.',
      promptLine: 'Press any key to reflect on what has happened.',
      staleEnglish: RegExp(r'\b(Sim|Não)\b'),
    ),
  ]) {
    test(
      '${testCase.locale} ratification votes localize all 50 state labels and counters at 80 columns',
      () async {
        await LcsI18n.initialize(testCase.locale);
        final frames = <List<String>>[];
        console.flush = () => frames.add(_snapshot());
        console.injectKey('x');
        console.injectKey('c');
        console.injectKey('x');
        console.injectKey('x');

        await tryToPassTermLimits();

        expect(console.width, equals(80));
        expect(states, hasLength(50));
        expect(LcsI18n.hasTranslation('Yea'), isTrue);
        expect(LcsI18n.hasTranslation('Nay'), isTrue);
        expect(LcsI18n.getMissingTranslations(), isNot(contains('Yea')));
        expect(LcsI18n.getMissingTranslations(), isNot(contains('Nay')));

        final votingFrames = frames
            .where((frame) => _line(frame, 23).isNotEmpty)
            .where(
              (frame) => testCase.counterPattern.hasMatch(_line(frame, 23)),
            )
            .toList();
        expect(votingFrames, isNotEmpty);
        for (final frame in votingFrames) {
          expect(
            _line(frame, 23),
            matches(testCase.counterPattern),
            reason: 'counter row should stay localized during voting',
          );
        }
        for (final frame in frames) {
          expect(
            frame.join(),
            isNot(matches(testCase.staleEnglish)),
            reason: 'voting screen leaked the other locale vote label',
          );
        }

        final finalFrame = _snapshot();
        for (final row in finalFrame) {
          expect(row.length, equals(80));
        }
        expect(_line(finalFrame, 23), equals(testCase.rejectedLine));
        expect(_line(finalFrame, 24), equals(testCase.promptLine));
        expect(finalFrame.join(), isNot(contains('{')));
        expect(finalFrame.join(), isNot(matches(testCase.staleEnglish)));

        for (var index = 0; index < states.length; index++) {
          final row = _stateRow(index);
          final column = _stateVoteColumn(index);
          final label = finalFrame[row].substring(column, column + 3);
          expect(
            testCase.stateLabels,
            contains(label),
            reason: '${states[index].name} vote label at row $row',
          );
          expect(
            finalFrame[row][column + 3],
            equals(' '),
            reason: '${states[index].name} vote label must fit its column',
          );
        }
      },
    );
  }
}
