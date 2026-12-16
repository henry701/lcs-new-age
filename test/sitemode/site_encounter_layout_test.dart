import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';

import '../test_support.dart';

String _consoleCells(int y, int start, int end) => console.buffer[y]
    .sublist(start, end)
    .map((character) => character.glyph)
    .join();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    mode = GameMode.site;
    await LcsI18n.initialize('pt_BR');
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  test('Portuguese encounter status stays out of the map preview', () {
    final observer = Creature()
      ..align = Alignment.liberal
      ..rawAttributes[Attribute.intelligence] = 10;
    pool.add(observer);

    encounter.add(
      Creature.fromId(CreatureTypeIds.swat, align: Alignment.conservative),
    );
    const mapSentinel = 'MAP PREVIEW';
    mvaddstr(12, 55, mapSentinel, noTranslate: true);

    printEncounter();

    expect(_consoleCells(12, 55, 55 + mapSentinel.length), mapSentinel);
    expect(_consoleCells(12, 49, 55).length, lessThanOrEqualTo(6));
    expect(console.buffer.every((row) => row.length == 80), isTrue);
  });

  test('Portuguese fleeing SWAT names preserve the acronym', () {
    final fleeing =
        Creature.fromId(CreatureTypeIds.swat, align: Alignment.conservative)
          ..blood = 0
          ..juice = 0
          ..nonCombatant = true;
    encounter.add(fleeing);

    printEncounter();

    expect(_consoleCells(12, 2, 19).trim(), equals('policial da SWAT'));
    expect(_consoleCells(12, 2, 19), isNot(contains('swat')));
  });

  test('Portuguese medical debt roles use localized encounter labels', () {
    final roleIds = [
      (CreatureTypeIds.actuary, 'Atuário'),
      (CreatureTypeIds.cpa, 'CPA'),
      (CreatureTypeIds.claimsAdjuster, 'Regulador de S'),
      (CreatureTypeIds.auditor, 'Auditor'),
      (CreatureTypeIds.officeWorker, 'Trabalhador de E'),
    ];
    for (final (id, _) in roleIds) {
      final role = Creature.fromId(id, align: Alignment.conservative)
        ..blood = 10000
        ..juice = 10000
        ..nonCombatant = false;
      encounter.add(role);
      expect(role.name, role.type.name);
    }

    printEncounter();

    for (var i = 0; i < roleIds.length; i++) {
      final renderedName = _consoleCells(12 + i, 2, 19).trimRight();
      if (roleIds[i].$1 == CreatureTypeIds.officeWorker) {
        expect(renderedName, equals('Funcionário'));
      } else {
        expect(renderedName, startsWith(roleIds[i].$2));
      }
    }
  });

  test(
    'Portuguese encounter compact label preserves the full role elsewhere',
    () {
      final role = Creature.fromId(
        CreatureTypeIds.officeWorker,
        align: Alignment.conservative,
      );

      expect(localizedCreatureName(role), equals('Trabalhador de Escritório'));
      expect(localizedEncounterCreatureName(role), equals('Funcionário'));
    },
  );

  test(
    'Portuguese foot chase roster renders police officers without clipping',
    () {
      final previousChaseSequence = chaseSequence;
      try {
        final observer = Creature()
          ..align = Alignment.liberal
          ..rawAttributes[Attribute.intelligence] = 12;
        pool.add(observer);
        mode = GameMode.footChase;
        chaseSequence = ChaseSequence(Site(SiteType.armsDealer));
        const healthValues = [80, 70, 60, 50, 40, 30];
        final officers = [
          for (var i = 0; i < 6; i++)
            Creature.fromId(CreatureTypeIds.cop, align: Alignment.conservative)
              ..blood = healthValues[i],
        ];
        for (final officer in officers) {
          officer.giveWeaponAndAmmo('WEAPON_9MM_HANDGUN', 4);
          officer.reload(false);
        }
        encounter.addAll(officers);

        printChaseEncounter();

        for (var i = 0; i < officers.length; i++) {
          final row = _consoleCells(12 + i, 0, console.width);
          expect(row, isNot(contains('…')));
          expect(strLenX(row.trimRight()), lessThanOrEqualTo(console.width));
          expect(_consoleCells(12 + i, 0, 1).trim(), equals('${i + 1}'));
          expect(
            _consoleCells(12 + i, 2, 19).trimRight(),
            equals('Of. Polícia'),
          );
          expect(
            _consoleCells(12 + i, 20, 36).trimRight(),
            equals('Unif. Policial'),
          );
          expect(
            _consoleCells(12 + i, 37, 48).trimRight(),
            equals('Pist. 9 mm'),
          );
          final health = _consoleCells(12 + i, 49, 55);
          expect(health, isNot(contains('…')));
          expect(health.trimRight(), equals('${healthValues[i]} +80'));
        }
      } finally {
        chaseSequence = previousChaseSequence;
      }
    },
  );

  test('Portuguese compact encounter police labels preserve full names', () {
    final officer = Creature.fromId(
      CreatureTypeIds.cop,
      align: Alignment.conservative,
    );
    expect(localizedCreatureName(officer), equals('Oficial de Polícia'));
    expect(localizedEncounterCreatureName(officer), equals('Of. Polícia'));

    final negotiator = Creature.fromId(
      CreatureTypeIds.cop,
      align: Alignment.conservative,
    )..name = 'Police Negotiator';
    expect(localizedCreatureName(negotiator), equals('Negociador Policial'));
    expect(localizedEncounterCreatureName(negotiator), equals('Neg. Policial'));

    final uniform = Clothing('CLOTHING_POLICEUNIFORM');
    expect(LcsI18n.tr(uniform.shortName), equals('Uniforme Policial'));
    expect(localizedEncounterClothingName(uniform), equals('Unif. Policial'));
  });

  test('Portuguese encounter health cells mark armor without clipping', () {
    final observer = Creature()
      ..align = Alignment.liberal
      ..rawAttributes[Attribute.intelligence] = 12;
    pool.add(observer);

    encounter.add(
      Creature.fromId(CreatureTypeIds.swat, align: Alignment.conservative)
        ..equippedClothing = Clothing('CLOTHING_SWATARMOR'),
    );

    printEncounter();

    final status = _consoleCells(12, 49, 55);
    expect(status, contains('+'));
    expect(status, isNot(contains('…')));
  });

  test('dead encounter rows do not expose negative health values', () {
    final dead =
        Creature.fromId(CreatureTypeIds.swat, align: Alignment.conservative)
          ..alive = false
          ..blood = -400
          ..equippedClothing = Clothing('CLOTHING_SWATARMOR');
    encounter.add(dead);

    printEncounter();

    expect(_consoleCells(12, 2, 19).trim(), isEmpty);
    expect(_consoleCells(12, 49, 55).trim(), isEmpty);
    expect(
      console.buffer.map((row) => row.map((cell) => cell.glyph).join()).join(),
      isNot(contains('-400')),
    );
  });
}
