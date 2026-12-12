import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/talk/talk_about_issues.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  test(
    'Portuguese free speech discussion uses the contraction neste',
    () async {
      gameState = GameState();
      await LcsI18n.initialize('pt_BR');
      mode = GameMode.base;
      erase();
      final speaker = Creature()
        ..name = 'Romi'
        ..rawAttributes[Attribute.intelligence] = 100000
        ..rawAttributes[Attribute.charisma] = 1
        ..rawSkill[Skill.persuasion] = -100;
      final target = Creature.fromId(CreatureTypeIds.gangUnit)
        ..align = Alignment.moderate;
      laws[Law.freeSpeech] = DeepAlignment.moderate;
      nextRngSeed = 50;
      console
        ..injectedKeys.clear()
        ..injectKey(' ')
        ..injectKey(' ');

      await talkAboutIssues(speaker, target);

      final argument = List.generate(
        4,
        (row) => console.buffer[10 + row].map((c) => c.glyph).join().trim(),
      ).join(' ').replaceAll(RegExp(r'\s+'), ' ');
      expect(argument, contains('Protestos e manifestações'));
      expect(argument, contains('neste país.'));
      expect(argument, isNot(contains('em este país')));
      expect(argument, contains('até com o que leem.'));
    },
  );
}
