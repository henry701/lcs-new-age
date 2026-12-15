import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/liberal_agenda.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';

const int _courtHeadingStartRow = 3;
const int _courtHeadingEndRow = 9;
const int _courtNamesColumn = 56;
const List<String> _courtNames = [
  'Alice Smith',
  'Bob Jones',
  'Carol White',
  'David Brown',
  'Elena Green',
  'Frank Black',
  'Grace Blue',
  'Henry Gold',
  'Iris Gray',
];

FullName _justice(String fullName) {
  final parts = fullName.split(' ');
  return FullName(parts.first, '', parts.last, Gender.male);
}

String _consoleRow(int y) =>
    console.buffer[y].map((character) => character.glyph).join();

String _consoleCells(int y, int start, int end) =>
    _consoleRow(y).substring(start, end);

Future<void> _renderAgendaMainPage() async {
  erase();
  console.injectKey('x');
  await liberalAgenda();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameState previousGameState;

  setUp(() {
    previousGameState = gameState;
    gameState = GameState();
    gameState.politics.court = List.filled(
      _courtNames.length,
      DeepAlignment.moderate,
    );
    gameState.politics.courtName = _courtNames.map(_justice).toList();
    LcsI18n.reset();
    console.injectedKeys.clear();
    console.lastKey = null;
    console.flush = () {};
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    gameState = previousGameState;
    console.injectedKeys.clear();
    console.lastKey = null;
    console.flush = () {};
    erase();
  });

  for (final (locale, supreme, court) in [
    ('en_US', 'SUPREME', 'COURT'),
    ('pt_BR', 'SUPREMA', 'CORTE'),
  ]) {
    test('$locale agenda renders vertical $supreme / $court heading', () async {
      await LcsI18n.initialize(locale);
      await _renderAgendaMainPage();

      expect(LcsI18n.tr('SUPREME'), equals(supreme));
      expect(LcsI18n.tr('COURT'), equals(court));

      for (
        var offset = 0;
        offset <= _courtHeadingEndRow - _courtHeadingStartRow;
        offset++
      ) {
        final row = _courtHeadingStartRow + offset;
        final supremeChar = offset < supreme.length ? supreme[offset] : ' ';
        final courtChar = offset < court.length ? court[offset] : ' ';
        expect(
          _consoleCells(row, 52, 56),
          equals('$supremeChar $courtChar '),
          reason: 'heading cells on row $row',
        );
      }

      for (var i = 0; i < _courtNames.length; i++) {
        final name = _courtNames[i];
        final row = _courtHeadingStartRow + i;
        expect(_consoleCells(row, 55, 56), equals(' '));
        expect(
          _consoleCells(row, _courtNamesColumn, 56 + name.length),
          equals(name),
        );
        expect(
          _consoleCells(row, 56 + name.length, 57 + name.length),
          equals(' '),
        );
      }

      expect(_consoleCells(14, 52, 53), equals('<'));
      for (var row = 0; row < console.height; row++) {
        expect(_consoleRow(row).length, lessThanOrEqualTo(console.width));
      }
    });
  }

  test('vertical court heading words fit and uppercase labels', () {
    expect(fitAgendaCourtHeadingWord('suprema'), equals('SUPREMA'));
    expect(fitAgendaCourtHeadingWord('CORTE'), equals('CORTE'));
    expect(fitAgendaCourtHeadingWord('SUPREME'), equals('SUPREME'));
    expect(
      fitAgendaCourtHeadingWord('supremo tribunal federal'),
      equals('SUPREMO'),
    );
  });
}
