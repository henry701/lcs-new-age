import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  late Site hospital;
  late Site safehouse;

  setUp(() async {
    await LcsI18n.initialize('en_US');
    gameState = GameState();
    makeWorld();
    hospital = sites.firstWhere((s) => s.type == SiteType.universityHospital);
    safehouse = sites.firstWhere((s) => s.type == SiteType.warehouse)
      ..controller = SiteController.lcs;
    console.injectedKeys.clear();
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  test(
    'healthy sleeper working at a hospital keeps site and activity',
    () async {
      final nurse =
          Creature.fromId(CreatureTypeIds.nurse, align: Alignment.liberal)
            ..name = 'Beatrice Rivera'
            ..sleeperAgent = true
            ..infiltration = 0.5
            ..activity = Activity(ActivityType.sleeperLiberal)
            ..workLocation = hospital
            ..location = hospital
            ..base = hospital
            ..daysHospitalized = 59;
      pool.add(nurse);
      console.injectKey('Enter');

      await dailyHealing();

      expect(nurse.hospitalized, isFalse);
      expect(nurse.location, same(hospital));
      expect(nurse.base, same(hospital));
      expect(nurse.activity.type, ActivityType.sleeperLiberal);
      expect(nurse.daysHospitalized, 0);
      expect(nurse.medicalBills, 0);
      expect(_consoleLine(8), isNot(contains('discharged')));
    },
  );

  test('hospitalized liberal discharges when fully healed', () async {
    final patient =
        Creature.fromId(
            CreatureTypeIds.collegeStudent,
            align: Alignment.liberal,
          )
          ..name = 'Ada Patient'
          ..activity = Activity(ActivityType.clinic)
          ..location = hospital
          ..base = safehouse;
    pool.add(patient);
    console.injectKey('Enter');

    await dailyHealing();

    expect(patient.location, same(safehouse));
    expect(patient.base, same(safehouse));
    expect(patient.activity.type, ActivityType.none);
    expect(patient.daysHospitalized, 0);
    expect(_consoleLine(8), contains('Ada Patient has been discharged from'));
  });

  test('injured liberal remains hospitalized while still healing', () async {
    final patient =
        Creature.fromId(
            CreatureTypeIds.collegeStudent,
            align: Alignment.liberal,
          )
          ..name = 'Injured Patient'
          ..location = hospital
          ..base = safehouse;
    patient.blood = patient.maxBlood ~/ 2;
    pool.add(patient);

    await dailyHealing();

    expect(patient.hospitalized, isTrue);
    expect(patient.location, same(hospital));
    expect(patient.activity.type, ActivityType.none);
    expect(patient.daysHospitalized, 1);
  });
}
