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

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    nextRngSeed = 1;
    await LcsI18n.initialize('pt_BR');
    console.injectedKeys.clear();
    console.lastKey = null;
    erase();
    mode = GameMode.base;
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  test('Portuguese privacy argument agrees across translated fragments', () {
    final argument = [
      LcsI18n.tr(
        'The intelligence community monitors innocent citizens, treating your',
      ),
      LcsI18n.tr(
        'private life like a library book they can check out at any time.',
      ),
    ].join(' ');

    expect(
      argument,
      'A comunidade de inteligência monitora cidadãos inocentes, tratando sua '
      'vida privada como um livro de biblioteca que pode pegar emprestado a '
      'qualquer momento.',
    );
  });

  test('Portuguese tax argument preserves the class structure meaning', () {
    final argument = [
      LcsI18n.tr(
        'The tax code has been designed to perpetuate an unjust class',
      ),
      LcsI18n.tr('structure that is keeping you oppressed.'),
    ].join(' ');

    expect(
      argument,
      'O código tributário foi projetado para perpetuar uma estrutura de '
      'classes injusta que mantém você oprimido.',
    );
  });

  test(
    'Portuguese drug policy discussion renders a grammatical argument',
    () async {
      final speaker = Creature()
        ..name = 'Alex'
        ..rawAttributes[Attribute.intelligence] = 100000
        ..rawAttributes[Attribute.charisma] = 1
        ..rawSkill[Skill.persuasion] = -100;
      final target = Creature.fromId(CreatureTypeIds.gangUnit)
        ..align = Alignment.moderate;
      laws[Law.drugs] = DeepAlignment.moderate;
      nextRngSeed = 7;
      console
        ..injectKey(' ')
        ..injectKey(' ');

      await talkAboutIssues(speaker, target);

      final argument = List.generate(
        4,
        (row) => _consoleLine(10 + row).trim(),
      ).join(' ').replaceAll(RegExp(r'\s+'), ' ');
      expect(
        argument,
        contains(
          'Precisamos parar de lotar prisões com usuários de drogas e '
          'intervir apenas quando as pessoas realmente precisam de ajuda.',
        ),
      );
    },
  );

  test(
    'failed issue-talk response starts below its localized response label',
    () async {
      final speaker = Creature()
        ..name = 'Alex'
        ..rawAttributes[Attribute.intelligence] = 100000
        ..rawAttributes[Attribute.charisma] = 1
        ..rawSkill[Skill.persuasion] = -100;
      final target = Creature.fromId(CreatureTypeIds.gangUnit)
        ..align = Alignment.moderate;

      console
        ..injectKey(' ')
        ..injectKey(' ');

      await talkAboutIssues(speaker, target);

      final rows = List.generate(console.buffer.length, _consoleLine);
      final responseLabelRow = rows.indexWhere(
        (line) => line.contains('responde,'),
      );
      expect(responseLabelRow, greaterThanOrEqualTo(0));
      expect(
        _consoleLine(responseLabelRow + 1),
        equals(' "Tanto faz." <se vira>'),
      );
    },
  );
}
