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
    ('pt_BR', 'Âncora de TV paga'),
    ('en_US', 'Cable News Anchor'),
  ]) {
    test(
      '$locale renders the cable anchor encounter and dialogue name',
      () async {
        await LcsI18n.initialize(locale);
        final anchor = Creature.fromId(
          CreatureTypeIds.newsAnchor,
          align: Alignment.conservative,
        );
        expect(anchor.name, 'Cable News Anchor');
        encounter.add(anchor);
        printEncounter();
        final label = console.buffer[12]
            .sublist(2, 19)
            .map((character) => character.glyph)
            .join()
            .trimRight();
        expect(label, expected);
        expect(localizedCreatureName(anchor), expected);
        expect(
          localizedProfessionName(anchor.type.name, Gender.female),
          expected,
        );
      },
    );
  }
}
