import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_sleepers.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    pool.clear();
    erase();
    LcsI18n.reset();
  });

  tearDown(() {
    pool.clear();
    erase();
    LcsI18n.reset();
  });

  for (final (locale, expected) in [
    ('pt_BR', 'Juiz Enforcador'),
    ('en_US', "Hangin' Judge"),
  ]) {
    test(
      '$locale renders the conservative judge in the sleeper list',
      () async {
        await LcsI18n.initialize(locale);
        final city = City('Seattle, WA', 'SEA', 'Birthplace of the LCS');
        final judge =
            Creature.fromId(
                CreatureTypeIds.conservativeJudge,
                align: Alignment.liberal,
              )
              ..name = 'Serge Kershaw'
              ..sleeperAgent = true
              ..workLocation = city;
        pool.add(judge);
        cities.add(city);
        console.injectKey('x');
        try {
          await activateSleepers();
          final occupation = console.buffer[2]
              .sublist(24, 41)
              .map((cell) => cell.glyph)
              .join()
              .trim();
          expect(occupation, expected);
        } finally {
          cities.remove(city);
        }
      },
    );
  }
}
