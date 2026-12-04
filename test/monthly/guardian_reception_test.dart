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
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    await LcsI18n.initialize('en_US');
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  final cases = <(int, int, String)>[
    (3, 10, 'little fanfare'),
    (4, 12, "doesn't have much impact"),
    (9, 12, "doesn't have much impact"),
    (10, 16, 'A prominent journalist investigates further'),
    (14, 16, 'A prominent journalist investigates further'),
    (15, 25, 'several major networks and publications'),
    (19, 25, 'several major networks and publications'),
    (20, 50, 'run it for weeks'),
    (24, 50, 'run it for weeks'),
    (25, 75, 'national scandal'),
  ];

  for (final (power, expectedPotency, expectedText) in cases) {
    test('judicial exposé reception at power $power', () async {
      final writer = Creature.fromId(CreatureTypeIds.hippie)
        ..name = 'Publisher'
        ..activity = Activity(ActivityType.writeGuardian);
      writer.rawSkill[Skill.writing] = power - 3;

      var seed = 0;
      while (true) {
        reseedRNG(seed: seed);
        lcsRandom(2); // The exposé selects one of two judge stories first.
        if (Dice.r2d6.roll() == 2) break;
        seed++;
      }
      reseedRNG(seed: seed);
      gameState.politics.publicOpinion[View.justices] = 50;
      gameState.politics.publicInterest[View.justices] = 0;
      console.injectKey('Enter');

      await printNews(lootTypes[LootTypeIds.judgeFiles]!, [writer]);

      final article = gameState.newsArchive.single;
      expect(article.priority, expectedPotency);
      expect(article.body, contains(expectedText));
      expect(article.effects[View.justices], expectedPotency / 2);
      expect(
        gameState.politics.publicOpinion[View.justices],
        50 + expectedPotency / 2,
      );
    });
  }
}
