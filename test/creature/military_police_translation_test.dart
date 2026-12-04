import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    gameState = GameState();
    mode = GameMode.site;
    erase();
  });
  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  for (final (locale, expected) in [
    ('pt_BR', 'Polícia Militar'),
    ('en_US', 'Military Police'),
  ]) {
    test(
      '$locale renders the military police encounter and dialogue name',
      () async {
        await LcsI18n.initialize(locale);
        final officer = Creature.fromId(
          CreatureTypeIds.militaryPolice,
          align: Alignment.conservative,
        );
        expect(officer.name, 'Military Police');
        encounter.add(officer);
        printEncounter();
        final label = console.buffer[12]
            .sublist(2, 19)
            .map((character) => character.glyph)
            .join()
            .trimRight();
        expect(label, expected);
        expect(localizedCreatureName(officer), expected);
      },
    );
  }
}
