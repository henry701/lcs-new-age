import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/elections.dart';
import 'package:lcs_new_age/politics/laws.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

String _consoleCells(int y, int start, int end) => console.buffer[y]
    .sublist(start, end)
    .map((character) => character.glyph)
    .join();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LcsI18n.reset();
    gameState = GameState();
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
      proposalNumbers: [
        'Proposição CA 445',
        'Iniciativa NE 445',
        'Emenda WY A',
        'Pauta OH 1',
        'Questão ME 2',
      ],
      yesLabel: 'Sim',
      noLabel: 'Não',
    ),
    (
      locale: 'en_US',
      proposalNumbers: [
        'CA Proposition 445',
        'NE Initiative 445',
        'WY Amendment A',
        'OH Issue 1',
        'ME Question 2',
      ],
      yesLabel: 'Yes',
      noLabel: 'No',
    ),
  ]) {
    test(
      '${testCase.locale} ballot measure tallies fit five rows across all percent values at 80 columns',
      () async {
        await LcsI18n.initialize(testCase.locale);
        expect(console.width, equals(80));
        final rightX = BallotMeasureLayout.rightX();
        expect(
          rightX,
          equals(console.width - BallotMeasureLayout.rightWidth()),
        );
        expect(
          rightX + BallotMeasureLayout.rightWidth(),
          equals(console.width),
        );

        final measures = [
          (law: Law.lgbtRights, progressive: false),
          (law: Law.labor, progressive: true),
          (law: Law.civilRights, progressive: true),
          (law: Law.healthcare, progressive: false),
          (law: Law.retirement, progressive: false),
        ];
        final voteCases = [
          (step: 999, yesVotes: 0, yesWin: false, direction: -1),
          (step: 999, yesVotes: 1, yesWin: false, direction: -1),
          (step: 999, yesVotes: 999, yesWin: true, direction: 1),
          (step: 999, yesVotes: 1000, yesWin: true, direction: 1),
          (step: 999, yesVotes: 1000, yesWin: true, direction: 1),
        ];
        final expectedTallies = [
          ('0.0', '100.0'),
          ('0.1', '99.9'),
          ('99.9', '0.1'),
          ('100.0', '0.0'),
          ('100.0', '0.0'),
        ];

        for (var i = 0; i < measures.length; i++) {
          drawBallotMeasureLabel(
            measureIndex: i,
            proposalNumber: testCase.proposalNumbers[i],
            law: measures[i].law,
            progressive: measures[i].progressive,
          );
          drawBallotMeasureTallies(
            measureIndex: i,
            electionStep: voteCases[i].step,
            yesVotes: voteCases[i].yesVotes,
            yesWin: voteCases[i].yesWin,
            direction: voteCases[i].direction,
          );
        }

        for (var i = 0; i < measures.length; i++) {
          final yesRow = BallotMeasureLayout.measureRow(i);
          final noRow = yesRow + 1;
          final expectedYes = '${testCase.yesLabel}: ${expectedTallies[i].$1}%';
          final expectedNo = '${testCase.noLabel}: ${expectedTallies[i].$2}%';
          final yesLine = _consoleLine(yesRow);
          final noLine = _consoleLine(noRow);

          expect(yesLine, endsWith(expectedYes));
          expect(noLine, endsWith(expectedNo));
          expect(yesLine.indexOf(expectedYes), equals(rightX));
          expect(noLine.indexOf(expectedNo), equals(rightX));
          expect(yesLine.length, lessThanOrEqualTo(console.width));
          expect(noLine.length, lessThanOrEqualTo(console.width));
          expect(
            _consoleCells(yesRow, rightX, console.width).trimRight(),
            equals(expectedYes),
          );
          expect(
            _consoleCells(noRow, rightX, console.width).trimRight(),
            equals(expectedNo),
          );

          final leftText = _consoleCells(
            yesRow,
            0,
            BallotMeasureLayout.rightX(),
          ).trimRight();
          expect(leftText, isNotEmpty);
          expect(
            strLenX(leftText),
            lessThanOrEqualTo(BallotMeasureLayout.leftWidth()),
          );
          expect(console.buffer[yesRow][rightX - 1].glyph, equals(' '));
          expect(_consoleCells(noRow, 0, rightX).trim(), isEmpty);
        }

        final finalYesRow = BallotMeasureLayout.measureRow(3);
        expect(
          _consoleLine(finalYesRow),
          endsWith('${testCase.yesLabel}: 100.0%'),
        );
        expect(
          _consoleLine(finalYesRow + 1),
          endsWith('${testCase.noLabel}: 0.0%'),
        );

        erase();
        drawBallotMeasureTallies(
          measureIndex: 0,
          electionStep: 9,
          yesVotes: 5,
          yesWin: false,
          direction: 1,
        );
        expect(
          _consoleLine(BallotMeasureLayout.measureRow(0)),
          endsWith('${testCase.yesLabel}: 0.5%'),
        );
        expect(
          _consoleLine(BallotMeasureLayout.measureRow(0) + 1),
          endsWith('${testCase.noLabel}: 0.5%'),
        );
      },
    );

    test(
      '${testCase.locale} long ballot measure label is fitted without covering tally column',
      () async {
        await LcsI18n.initialize(testCase.locale);
        drawBallotMeasureLabel(
          measureIndex: 0,
          proposalNumber: 'Proposição Estadual Extraordinária 445',
          law: Law.lgbtRights,
          progressive: false,
        );
        drawBallotMeasureTallies(
          measureIndex: 0,
          electionStep: 999,
          yesVotes: 1000,
          yesWin: true,
          direction: 1,
        );
        final row = BallotMeasureLayout.measureRow(0);
        final rightX = BallotMeasureLayout.rightX();
        final leftText = _consoleCells(row, 0, rightX).trimRight();
        expect(leftText, endsWith('…'));
        expect(
          strLenX(leftText),
          lessThanOrEqualTo(BallotMeasureLayout.leftWidth()),
        );
        expect(console.buffer[row][rightX - 1].glyph, equals(' '));
        expect(
          _consoleCells(row, rightX, console.width).trimRight(),
          equals('${testCase.yesLabel}: 100.0%'),
        );
        expect(
          _consoleCells(row + 1, rightX, console.width).trimRight(),
          equals('${testCase.noLabel}: 0.0%'),
        );
      },
    );
  }
}
