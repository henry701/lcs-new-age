import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/supreme_court.dart';
import 'package:lcs_new_age/utils/colors.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join();

String _leftColumnLine(int y) => console.buffer[y]
    .take(supremeCourtLeftColumnWidth)
    .map((character) => character.glyph)
    .join()
    .trimRight();

String _renderedPrecedent(int row) => [
  _leftColumnLine(row),
  _leftColumnLine(row + 1),
].where((line) => line.isNotEmpty).join(' ');

void _expectVoteColumns(int caseRow, String change, String status) {
  expect(
    _consoleLine(caseRow).substring(supremeCourtVoteColumn),
    startsWith(LcsI18n.processString('{votes} for Change', {'votes': change})),
  );
  expect(
    _consoleLine(caseRow + 1).substring(supremeCourtVoteColumn),
    startsWith(
      LcsI18n.processString('{votes} for Status Quo', {'votes': status}),
    ),
  );
  expect(_consoleLine(caseRow + 1)[supremeCourtVoteColumn - 1], equals(' '));
}

void _drawVoteLabels(int caseRow, String change, String status) {
  mvaddstr(
    caseRow,
    supremeCourtVoteColumn,
    '{votes} for Change',
    params: {'votes': change},
  );
  mvaddstr(
    caseRow + 1,
    supremeCourtVoteColumn,
    '{votes} for Status Quo',
    params: {'votes': status},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    LcsI18n.reset();
    erase();
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  test(
    'long Portuguese Supreme Court precedents wrap completely and leave both vote columns intact',
    () {
      const precedents = [
        'expand landlord rights',
        'curtail abusive police behavior',
        'require prisons to focus on rehabilitation',
        'bias elections toward incumbents',
      ];

      for (var index = 0; index < precedents.length; index++) {
        final caseRow = index * 3 + 2;
        final precedentRow = caseRow + 1;
        renderSupremeCourtPrecedent(
          precedentRow,
          precedents[index],
          lightGreen,
        );
        _drawVoteLabels(caseRow, '4', '6');

        final expected =
            '${LcsI18n.tr('A new precedent would ')}'
            '${LcsI18n.tr(precedents[index])}.';
        expect(
          _renderedPrecedent(precedentRow),
          equals(expected),
          reason: precedents[index],
        );
        expect(_renderedPrecedent(precedentRow), isNot(contains('…')));
        expect(_renderedPrecedent(precedentRow), isNot(contains('...')));
        expect(
          strLenX(_leftColumnLine(precedentRow)),
          lessThanOrEqualTo(supremeCourtLeftColumnWidth),
        );
        expect(
          strLenX(_leftColumnLine(precedentRow + 1)),
          lessThanOrEqualTo(supremeCourtLeftColumnWidth),
        );
        expect(
          strLenX(_consoleLine(precedentRow)),
          lessThanOrEqualTo(console.width),
        );
        expect(_consoleLine(precedentRow).length, equals(CONSOLE_WIDTH));
        _expectVoteColumns(caseRow, '4', '6');
      }

      expect(
        _consoleLine(2).substring(supremeCourtVoteColumn),
        startsWith('4 pela Mudança'),
      );
      expect(
        _consoleLine(5).substring(supremeCourtVoteColumn),
        startsWith('4 pela Mudança'),
      );
      expect(LcsI18n.getMissingTranslations(), isEmpty);
    },
  );

  test('pt_BR extend healthcare rights displays the complete sentence', () {
    const precedent = 'extend healthcare rights';
    expect(
      fitSupremeCourtPrecedent(precedent),
      equals('alargar os direitos dos cuidados de saúde'),
    );
    expect(fitSupremeCourtPrecedent(precedent), isNot(contains('…')));
    const caseRow = 2;
    const precedentRow = caseRow + 1;
    renderSupremeCourtPrecedent(precedentRow, precedent, lightGreen);
    _drawVoteLabels(caseRow, '4', '6');

    final rendered = _renderedPrecedent(precedentRow);
    expect(
      rendered,
      equals(
        'Um novo precedente seria alargar os direitos dos cuidados de saúde.',
      ),
    );
    expect(rendered, isNot(contains('…')));
    expect(_leftColumnLine(precedentRow), contains('cuidados de'));
    expect(_leftColumnLine(precedentRow + 1), equals('saúde.'));
    expect(_consoleLine(precedentRow).length, equals(CONSOLE_WIDTH));
    expect(strLenX(_leftColumnLine(precedentRow)), lessThanOrEqualTo(62));
    expect(
      strLenX(_consoleLine(precedentRow)),
      lessThanOrEqualTo(console.width),
    );
    _expectVoteColumns(caseRow, '4', '6');
  });

  test(
    'en_US Supreme Court precedents keep their single-line layout',
    () async {
      LcsI18n.reset();
      erase();
      await LcsI18n.initialize('en_US');

      const precedent = 'extend healthcare rights';
      const caseRow = 2;
      const precedentRow = caseRow + 1;
      renderSupremeCourtPrecedent(precedentRow, precedent, lightGreen);
      _drawVoteLabels(caseRow, '4', '6');

      expect(
        _leftColumnLine(precedentRow),
        equals('A new precedent would extend healthcare rights.'),
      );
      expect(_leftColumnLine(precedentRow + 1), isEmpty);
      expect(_leftColumnLine(precedentRow), isNot(contains('…')));
      expect(_consoleLine(precedentRow).length, equals(CONSOLE_WIDTH));
      expect(strLenX(_leftColumnLine(precedentRow)), lessThanOrEqualTo(62));
      _expectVoteColumns(caseRow, '4', '6');

      erase();
      const longPrecedent = 'require prisons to focus on rehabilitation';
      renderSupremeCourtPrecedent(precedentRow, longPrecedent, lightGreen);
      _drawVoteLabels(caseRow, '4', '6');
      expect(
        _renderedPrecedent(precedentRow),
        equals(
          'A new precedent would require prisons to focus on rehabilitation.',
        ),
      );
      expect(_renderedPrecedent(precedentRow), isNot(contains('…')));
      expect(_leftColumnLine(precedentRow), isNot(contains('…')));
      expect(_leftColumnLine(precedentRow + 1), isNot(contains('…')));
      _expectVoteColumns(caseRow, '4', '6');
    },
  );

  test(
    'pt_BR torture precedent composes the complete Farnsworth sentence without clipping',
    () {
      const precedent = 'allow torture in interrogations';
      const caseRow = 2;
      const precedentRow = caseRow + 1;

      erase();
      move(caseRow, 0);
      addstr(
        '{name1} {versus} {name2}',
        params: {
          'name1': 'Farnsworth',
          'versus': 'v.',
          'name2': 'United States',
        },
      );
      _drawVoteLabels(caseRow, '5', '4');
      renderSupremeCourtPrecedent(precedentRow, precedent, red);

      expect(
        fitSupremeCourtPrecedent(precedent),
        equals('permitir tortura em interrogatórios'),
      );
      final rendered = _renderedPrecedent(precedentRow);
      expect(
        rendered,
        equals('Um novo precedente seria permitir tortura em interrogatórios.'),
      );
      expect(rendered, isNot(contains('seria permitem')));
      expect(rendered, isNot(contains('…')));
      expect(rendered, isNot(contains('...')));
      expect(
        _consoleLine(caseRow).trimRight(),
        startsWith('Farnsworth v. United States'),
      );
      expect(CONSOLE_WIDTH, equals(80));
      expect(_consoleLine(precedentRow).length, equals(CONSOLE_WIDTH));
      expect(_consoleLine(precedentRow + 1).length, equals(CONSOLE_WIDTH));
      expect(
        strLenX(_leftColumnLine(precedentRow)),
        lessThanOrEqualTo(supremeCourtLeftColumnWidth),
      );
      expect(
        strLenX(_leftColumnLine(precedentRow + 1)),
        lessThanOrEqualTo(supremeCourtLeftColumnWidth),
      );
      expect(
        strLenX(_consoleLine(precedentRow)),
        lessThanOrEqualTo(console.width),
      );
      _expectVoteColumns(caseRow, '5', '4');
      expect(LcsI18n.getMissingTranslations(), isEmpty);
    },
  );

  test(
    'every pt_BR Supreme Court precedent composes as an infinitive without clipping',
    () {
      final source = File('lib/politics/supreme_court.dart').readAsStringSync();
      final precedents = RegExp(
        r'precedent = "([^"]+)";',
      ).allMatches(source).map((match) => match.group(1)!).toList();

      expect(precedents, isNotEmpty);
      expect(precedents.length, equals(precedents.toSet().length));
      expect(
        precedents,
        containsAll([
          'allow torture in interrogations',
          'ban torture in interrogations',
        ]),
      );
      expect(CONSOLE_WIDTH, equals(80));

      const prefix = 'Um novo precedente seria ';
      expect(
        LcsI18n.processString('A new precedent would ', null),
        equals(prefix),
      );
      final infinitive = RegExp(r'^[a-zà-ÿ]+(?:ar|er|ir)(?:\s|$)');
      final conjugated = RegExp(
        r'seria (?:permitem|proíbem|desequilibram|apoiam|exigem|Garantia)\b',
      );
      const caseRow = 2;
      const precedentRow = caseRow + 1;

      for (final precedent in precedents) {
        erase();
        _drawVoteLabels(caseRow, '4', '6');
        renderSupremeCourtPrecedent(precedentRow, precedent, lightGreen);

        final translated = fitSupremeCourtPrecedent(precedent);
        final rendered = _renderedPrecedent(precedentRow);
        expect(
          infinitive.hasMatch(translated),
          isTrue,
          reason: '$precedent must compose after "seria": $translated',
        );
        expect(
          conjugated.hasMatch(rendered),
          isFalse,
          reason: '$precedent composed with a conjugated verb: $rendered',
        );
        expect(rendered, equals('$prefix$translated.'), reason: precedent);
        expect(rendered, isNot(contains('…')), reason: precedent);
        expect(rendered, isNot(contains('...')), reason: precedent);
        expect(
          wrapSupremeCourtPrecedent(precedent).length,
          lessThanOrEqualTo(maxSupremeCourtPrecedentLines),
          reason: precedent,
        );
        expect(
          strLenX(_leftColumnLine(precedentRow)),
          lessThanOrEqualTo(supremeCourtLeftColumnWidth),
          reason: precedent,
        );
        expect(
          strLenX(_leftColumnLine(precedentRow + 1)),
          lessThanOrEqualTo(supremeCourtLeftColumnWidth),
          reason: precedent,
        );
        expect(
          _consoleLine(precedentRow).length,
          equals(CONSOLE_WIDTH),
          reason: precedent,
        );
        expect(
          _consoleLine(precedentRow + 1).length,
          equals(CONSOLE_WIDTH),
          reason: precedent,
        );
        expect(
          strLenX(_consoleLine(precedentRow)),
          lessThanOrEqualTo(console.width),
          reason: precedent,
        );
        _expectVoteColumns(caseRow, '4', '6');
      }
      expect(LcsI18n.getMissingTranslations(), isEmpty);
    },
  );

  test(
    'every en_US Supreme Court precedent composes grammatically without clipping',
    () async {
      LcsI18n.reset();
      erase();
      await LcsI18n.initialize('en_US');

      final source = File('lib/politics/supreme_court.dart').readAsStringSync();
      final precedents = RegExp(
        r'precedent = "([^"]+)";',
      ).allMatches(source).map((match) => match.group(1)!).toList();

      expect(precedents, isNotEmpty);
      expect(CONSOLE_WIDTH, equals(80));
      const caseRow = 2;
      const precedentRow = caseRow + 1;

      for (final precedent in precedents) {
        erase();
        _drawVoteLabels(caseRow, '4', '6');
        renderSupremeCourtPrecedent(precedentRow, precedent, lightGreen);

        final rendered = _renderedPrecedent(precedentRow);
        expect(
          rendered,
          equals('A new precedent would $precedent.'),
          reason: precedent,
        );
        expect(rendered, isNot(contains('…')), reason: precedent);
        expect(rendered, isNot(contains('...')), reason: precedent);
        expect(
          wrapSupremeCourtPrecedent(precedent).length,
          lessThanOrEqualTo(maxSupremeCourtPrecedentLines),
          reason: precedent,
        );
        expect(
          strLenX(_leftColumnLine(precedentRow)),
          lessThanOrEqualTo(supremeCourtLeftColumnWidth),
          reason: precedent,
        );
        expect(
          strLenX(_leftColumnLine(precedentRow + 1)),
          lessThanOrEqualTo(supremeCourtLeftColumnWidth),
          reason: precedent,
        );
        expect(
          _consoleLine(precedentRow).length,
          equals(CONSOLE_WIDTH),
          reason: precedent,
        );
        expect(
          _consoleLine(precedentRow + 1).length,
          equals(CONSOLE_WIDTH),
          reason: precedent,
        );
        _expectVoteColumns(caseRow, '4', '6');
      }
    },
  );
}
