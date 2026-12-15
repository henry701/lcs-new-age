import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import '../test_support.dart';

String _consoleCells(int y, int start, int end) => console.buffer[y]
    .sublist(start, end)
    .map((character) => character.glyph)
    .join();

Creature _liberalWithCompactSkills() {
  return Creature()
    ..align = Alignment.liberal
    ..name = 'Skill Tester'
    ..rawSkill[Skill.disguise] = 12
    ..rawSkillXP[Skill.disguise] = 0
    ..rawSkill[Skill.music] = 3
    ..rawSkillXP[Skill.music] = 11
    ..rawSkill[Skill.persuasion] = 40
    ..rawSkillXP[Skill.persuasion] = 200
    ..rawSkill[Skill.security] = 17
    ..rawSkillXP[Skill.security] = 78
    ..rawSkill[Skill.writing] = 5
    ..rawSkillXP[Skill.writing] = 150;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    LcsI18n.reset();
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  for (final locale in ['pt_BR', 'en_US']) {
    test('$locale compact profile shows skill level and XP percent', () async {
      await LcsI18n.initialize(locale);
      final liberal = _liberalWithCompactSkills();

      printCreatureInfo(liberal);

      const skillColumnX = 31;
      const skillColumnWidth = 17;
      const separatorX = skillColumnX + skillColumnWidth;
      expect(
        _consoleCells(2, skillColumnX, separatorX).trimRight(),
        equals(locale == 'pt_BR' ? 'Habilidades Prin…' : 'Top Skills:'),
      );
      final expectedRows = [
        (Skill.persuasion, '40.40'),
        (Skill.security, '17.28'),
        (Skill.disguise, '12.00'),
        (Skill.writing, '5.99+'),
        (Skill.music, '3.08'),
      ];
      for (var i = 0; i < expectedRows.length; i++) {
        final (skill, value) = expectedRows[i];
        expect(
          _consoleCells(3 + i, skillColumnX, separatorX).trimRight(),
          equals('${skill.localizedName}: $value'),
          reason: '$locale row ${3 + i}',
        );
      }
      for (var y = 2; y <= 7; y++) {
        expect(
          console.buffer[y][separatorX].glyph,
          equals(' '),
          reason: '$locale separator row $y',
        );
      }
      expect(
        console.buffer.every((row) => row.length == console.width),
        isTrue,
      );
    });
  }
}
