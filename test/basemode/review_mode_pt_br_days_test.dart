import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import '../test_support.dart';

String _row(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

String _cells(int y, int start, int end) => console.buffer[y]
    .sublist(start, end)
    .map((character) => character.glyph)
    .join();

Future<void> _renderReview(ReviewMode mode) async {
  erase();
  console.injectKey('x');
  await reviewMode(mode);
}

Creature _awayCreature(int days) => Creature()
  ..name = 'Liberal Ausente'
  ..align = Alignment.liberal
  ..vacationDaysLeft = days;

Creature _hostageCreature(int days) => Creature()
  ..name = 'Refém Conservador'
  ..align = Alignment.conservative
  ..daysSinceJoined = days;

Creature _deadCreature(int days) => Creature()
  ..name = 'Liberal Morto'
  ..align = Alignment.liberal
  ..alive = false
  ..daysSinceDeath = days;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() {
    LcsI18n.reset();
    pool.clear();
    erase();
  });

  tearDown(() {
    pool.clear();
    LcsI18n.reset();
    erase();
  });

  test(
    'pt_BR review lists pluralize days as Dias without English units',
    () async {
      await LcsI18n.initialize('pt_BR');
      final cases = [
        (ReviewMode.away, _awayCreature(4), '4 Dias', 'DIAS ATÉ VOLTAR'),
        (
          ReviewMode.hostages,
          _hostageCreature(2),
          '2 Dias',
          'DIAS EM CATIVEIRO',
        ),
        (ReviewMode.dead, _deadCreature(3), '3 Dias', 'DIAS DESDE A MORTE'),
      ];

      for (final (mode, creature, expected, expectedHeader) in cases) {
        pool
          ..clear()
          ..add(creature);
        await _renderReview(mode);

        final trailing = _cells(
          2,
          ManagementTableLayout.trailingX,
          console.width,
        );
        expect(trailing.trim(), expected, reason: mode.name);
        expect(
          _cells(1, ManagementTableLayout.trailingX, console.width).trim(),
          startsWith(expectedHeader),
          reason: mode.name,
        );
        expect(_row(2), isNot(contains('Days')), reason: mode.name);
        expect(_row(2), isNot(contains('Day')), reason: mode.name);
        expect(_row(2).length, lessThanOrEqualTo(console.width));
        expect(
          _cells(2, 0, ManagementTableLayout.trailingX),
          isNot(contains('Dia')),
          reason: mode.name,
        );
      }
    },
  );

  test('pt_BR review lists use singular Dia for a single day', () async {
    await LcsI18n.initialize('pt_BR');
    final cases = [
      (ReviewMode.away, _awayCreature(1), '1 Dia'),
      (ReviewMode.hostages, _hostageCreature(1), '1 Dia'),
      (ReviewMode.dead, _deadCreature(1), '1 Dia'),
    ];

    for (final (mode, creature, expected) in cases) {
      pool
        ..clear()
        ..add(creature);
      await _renderReview(mode);

      final trailing = _cells(
        2,
        ManagementTableLayout.trailingX,
        console.width,
      );
      expect(trailing.trim(), expected, reason: mode.name);
      expect(_row(2), isNot(contains('Day')), reason: mode.name);
      expect(_row(2).length, lessThanOrEqualTo(console.width));
    }
  });

  test(
    'pt_BR review days keep long counts inside the trailing column',
    () async {
      await LcsI18n.initialize('pt_BR');
      pool.add(_awayCreature(365));

      await _renderReview(ReviewMode.away);

      expect(
        _cells(2, ManagementTableLayout.trailingX, console.width).trim(),
        '365 Dias',
      );
      expect(_row(2).length, lessThanOrEqualTo(console.width));
      expect(
        _cells(2, 0, ManagementTableLayout.trailingX).trimRight(),
        endsWith('Ausente'),
      );
    },
  );

  test('English review lists keep Day and Days wording', () async {
    await LcsI18n.initialize('en_US');
    final cases = [
      (ReviewMode.away, _awayCreature(4), '4 Days'),
      (ReviewMode.hostages, _hostageCreature(1), '1 Day'),
      (ReviewMode.dead, _deadCreature(2), '2 Days'),
    ];

    for (final (mode, creature, expected) in cases) {
      pool
        ..clear()
        ..add(creature);
      await _renderReview(mode);

      final trailing = _cells(
        2,
        ManagementTableLayout.trailingX,
        console.width,
      );
      expect(trailing.trim(), expected, reason: mode.name);
      expect(_row(2), isNot(contains('Dia')), reason: mode.name);
      expect(_row(2).length, lessThanOrEqualTo(console.width));
    }
  });
}
