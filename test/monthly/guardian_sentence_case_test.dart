import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/dice.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    gameState = GameState();
    erase();
  });
  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  final cases = <(int, String)>[
    (4, 'não tem muito impacto'),
    (10, 'recebe mais visualizações que o normal'),
    (15, 'apresenta as evidências'),
    (20, 'é eletrizante'),
    (25, 'transforma a narrativa da mídia'),
  ];
  for (final (activity, skill, expectedSubject) in [
    (ActivityType.writeGuardian, Skill.writing, 'O artigo'),
    (ActivityType.streamGuardian, Skill.persuasion, 'A transmissão'),
  ]) {
    for (final (power, outcome) in cases) {
      test(
        '$activity power $power begins the paragraph in uppercase',
        () async {
          await LcsI18n.initialize('pt_BR');
          final publisher = Creature.fromId(CreatureTypeIds.hippie)
            ..name = 'Anya'
            ..activity = Activity(activity);
          publisher.rawSkill[skill] =
              power - 3 + (activity == ActivityType.streamGuardian ? 5 : 0);
          var seed = 0;
          while (true) {
            reseedRNG(seed: seed);
            lcsRandom(2);
            if (Dice.r2d6.roll() == 2) break;
            seed++;
          }
          reseedRNG(seed: seed);
          console.injectKey('Enter');
          await printNews(lootTypes[LootTypeIds.judgeFiles]!, [publisher]);
          expect(
            gameState.newsArchive.single.body,
            contains('\n\n$expectedSubject de Anya sobre isso $outcome.'),
          );
        },
      );
    }
  }

  test('Portuguese fallback piece starts with uppercase', () async {
    await LcsI18n.initialize('pt_BR');
    final publishers = List.generate(4, (i) {
      final p = Creature.fromId(CreatureTypeIds.hippie)
        ..activity = Activity(ActivityType.writeGuardian);
      p.rawSkill[Skill.writing] = -100;
      return p;
    });
    console.injectKey('Enter');
    await printNews(lootTypes[LootTypeIds.judgeFiles]!, publishers);
    expect(
      gameState.newsArchive.single.body,
      contains('\n\nA peça de autoria coletiva'),
    );
  });

  test('English retains lowercase article after the name', () async {
    await LcsI18n.initialize('en_US');
    final publisher = Creature.fromId(CreatureTypeIds.hippie)
      ..name = 'Anya'
      ..activity = Activity(ActivityType.writeGuardian);
    publisher.rawSkill[Skill.writing] = 30;
    console.injectKey('Enter');
    await printNews(lootTypes[LootTypeIds.judgeFiles]!, [publisher]);
    expect(
      gameState.newsArchive.single.body,
      contains("\n\nAnya's article about this transforms the media narrative."),
    );
  });

  test('English fallback retains the squad as the author', () async {
    await LcsI18n.initialize('en_US');
    final publishers = List.generate(4, (i) {
      final publisher = Creature.fromId(CreatureTypeIds.hippie)
        ..activity = Activity(ActivityType.writeGuardian);
      publisher.rawSkill[Skill.writing] = -100;
      return publisher;
    });
    console.injectKey('Enter');
    await printNews(lootTypes[LootTypeIds.judgeFiles]!, publishers);
    expect(
      gameState.newsArchive.single.body,
      contains("\n\nThe squad's piece about this doesn't have much impact."),
    );
  });
}
