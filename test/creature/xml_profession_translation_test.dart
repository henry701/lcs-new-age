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

  for (final (locale, encounterName, profession) in const [
    ('en_US', 'Angry Juror', 'Juror'),
    ('pt_BR', 'Jurado Furioso', 'Jurada'),
  ]) {
    test('$locale has every XML profession and encounter label', () async {
      await LcsI18n.initialize(locale);
      final labels = {
        for (final type in creatureTypes.values) ...[
          type.name,
          ...type.encounterNames,
        ],
      };
      expect(labels, isNotEmpty);
      expect(labels.where((label) => !LcsI18n.hasTranslation(label)), isEmpty);
    });

    test(
      '$locale distinguishes the juror encounter from the profession',
      () async {
        await LcsI18n.initialize(locale);
        final juror = Creature.fromId(
          CreatureTypeIds.juror,
          align: Alignment.moderate,
        );
        encounter.add(juror);
        printEncounter();

        final label = console.buffer[12]
            .sublist(2, 19)
            .map((cell) => cell.glyph)
            .join()
            .trimRight();
        expect(label, encounterName);
        expect(localizedCreatureName(juror), encounterName);
        expect(
          localizedProfessionName(juror.type.name, Gender.female),
          profession,
        );
      },
    );
  }

  test(
    'Portuguese professions fit the roster and agree where supported',
    () async {
      await LcsI18n.initialize('pt_BR');
      for (final (id, male, female, nonbinary) in const [
        (CreatureTypeIds.baker, 'Padeiro', 'Padeira', 'Padeire'),
        (
          CreatureTypeIds.bankManager,
          'Gerente Bancário',
          'Gerente Bancária',
          'Gerente Bancárie',
        ),
        (CreatureTypeIds.garbageman, 'Gari', 'Gari', 'Gari'),
        (CreatureTypeIds.prisoner, 'Prisioneiro', 'Prisioneira', 'Prisioneire'),
        (CreatureTypeIds.barista, 'Barista', 'Barista', 'Barista'),
        (CreatureTypeIds.socialite, 'Socialite', 'Socialite', 'Socialite'),
      ]) {
        final name = creatureTypes[id]!.name;
        expect(localizedProfessionName(name, Gender.male), male);
        expect(localizedProfessionName(name, Gender.female), female);
        expect(localizedProfessionName(name, Gender.nonbinary), nonbinary);
        expect(strLenX(male), lessThanOrEqualTo(17));
      }
    },
  );
}
