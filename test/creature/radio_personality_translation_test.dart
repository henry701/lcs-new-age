import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/gender.dart';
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

  test(
    'Portuguese radio personality encounter and dialogue names are localized',
    () {
      final host = Creature.fromId(
        CreatureTypeIds.radioPersonality,
        align: Alignment.conservative,
      );
      expect(host.name, 'Radio Personality');
      expect(host.type.name, 'Radio Personality');
      expect(localizedCreatureName(host), 'Radialista');
      encounter.add(host);
      printEncounter();
      final label = console.buffer[12]
          .sublist(2, 19)
          .map((character) => character.glyph)
          .join()
          .trimRight();
      expect(label, 'Radialista');
      expect(
        localizedProfessionName(host.type.name, Gender.female),
        'Radialista',
      );
    },
  );

  test('English keeps the encounter and profession names unchanged', () async {
    LcsI18n.reset();
    await LcsI18n.initialize('en_US');
    final host = Creature.fromId(
      CreatureTypeIds.radioPersonality,
      align: Alignment.conservative,
    );
    expect(localizedCreatureName(host), 'Radio Personality');
    expect(
      localizedProfessionName(host.type.name, Gender.female),
      'Radio Personality',
    );
  });
}
