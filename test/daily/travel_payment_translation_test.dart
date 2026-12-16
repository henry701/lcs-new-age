import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    erase();
    move(0, 0);
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  const scenarios = [
    ('pt_BR', r'Apoio pagou US$ 100 para viajar para Sede de Inteligência.'),
    ('en_US', r'Apoio paid $100 to travel to Intelligence HQ.'),
  ];

  for (final (locale, expected) in scenarios) {
    test(
      '$locale travel payment message formats the price as currency',
      () async {
        await LcsI18n.initialize(locale);
        gameState = GameState();
        makeWorld();
        ledger.forceSetFunds(1000);

        final seattle = cities.firstWhere((c) => c.name == 'Seattle, WA');
        final newYork = cities.firstWhere((c) => c.name == 'New York, NY');
        final safehouse = seattle.sites.firstWhere(
          (s) => s.type == SiteType.warehouse,
        )..controller = SiteController.lcs;
        final destination =
            newYork.sites.firstWhere((s) => s.type == SiteType.warehouse)
              ..controller = SiteController.lcs
              ..rename('Intelligence HQ', 'Int. HQ');

        final member =
            Creature.fromId(
                CreatureTypeIds.collegeStudent,
                align: Alignment.liberal,
              )
              ..name = 'Apoio'
              ..location = safehouse
              ..base = safehouse
              ..activity = Activity(
                ActivityType.visit,
                idString: destination.idString,
              );
        final vehicle = Vehicle(VehicleTypeIds.sportsCar);
        vehiclePool.add(vehicle);
        member
          ..preferredCarId = vehicle.id
          ..preferredDriver = true;
        pool.add(member);
        final squad = Squad()
          ..name = 'Apoio'
          ..activity = Activity(
            ActivityType.visit,
            idString: destination.idString,
          );
        squad.members.add(member);
        squads.add(squad);

        final advance = advanceSquadsForTesting();
        await pumpEventQueue();
        try {
          final rendered = _consoleLine(8).trim();
          expect(rendered, equals(expected));
          expect(rendered, isNot(matches(RegExp(r'(?:pagou|paid) 100\b'))));
          expect(ledger.funds, equals(900));
          expect(ledger.expense[Expense.travel], equals(100));
        } finally {
          console.injectKey('Enter');
          await pumpEventQueue();
          console.injectKey('Enter');
          await advance;
        }
      },
    );
  }

  test('advance-day travel price uses the locale currency helper', () {
    final source = File('lib/daily/advance_day.dart').readAsStringSync();
    expect(source, contains('"price": LcsI18n.currencyAmount(price),'));
    expect(source, isNot(contains('"price": price,')));
  });
}
