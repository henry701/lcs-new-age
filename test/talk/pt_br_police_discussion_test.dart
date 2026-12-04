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

  Future<String> argumentForSeed(int seed) async {
    gameState = GameState();
    mode = GameMode.base;
    erase();
    final speaker = Creature()
      ..name = 'Romi'
      ..rawAttributes[Attribute.intelligence] = 100000
      ..rawAttributes[Attribute.charisma] = 1
      ..rawSkill[Skill.persuasion] = -100;
    final target = Creature.fromId(CreatureTypeIds.gangUnit)
      ..align = Alignment.moderate;
    laws[Law.policeReform] = DeepAlignment.moderate;
    nextRngSeed = seed;
    console
      ..injectedKeys.clear()
      ..injectKey(' ')
      ..injectKey(' ');
    await talkAboutIssues(speaker, target);
    return List.generate(
      4,
      (i) => console.buffer[10 + i].map((c) => c.glyph).join().trim(),
    ).join(' ').replaceAll(RegExp(r'\s+'), ' ');
  }

  test('Portuguese police argument conjugates the verb', () async {
    await LcsI18n.initialize('pt_BR');
    String? argument;
    int? selectedSeed;
    for (var seed = 0; seed < 300; seed++) {
      final result = await argumentForSeed(seed);
      if (result.contains('Racismo sistêmico')) {
        argument = result;
        selectedSeed = seed;
        break;
      }
    }
    expect(argument, isNotNull, reason: 'A conversa policial deve ser gerada');
    expect(
      argument,
      contains('desproporcionalmente prejudicam comunidades marginalizadas.'),
    );
    expect(argument, isNot(contains('prejudicar comunidades marginalizadas')));
    await LcsI18n.setLocale('en_US');
    final english = await argumentForSeed(selectedSeed!);
    expect(
      english,
      contains('disproportionately harm marginalized communities.'),
    );
  });
}
