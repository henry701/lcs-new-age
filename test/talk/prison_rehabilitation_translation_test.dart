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

String argumentText() => List.generate(
  4,
  (row) => console.buffer[10 + row].map((cell) => cell.glyph).join().trim(),
).join(' ').replaceAll(RegExp(r'\s+'), ' ');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState();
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

  Future<String> talkIn(String locale) async {
    await LcsI18n.initialize(locale);
    final speaker = Creature()
      ..name = 'Alex'
      ..rawAttributes[Attribute.intelligence] = 100000
      ..rawAttributes[Attribute.charisma] = 1
      ..rawSkill[Skill.persuasion] = -100;
    final target = Creature.fromId(CreatureTypeIds.gangUnit)
      ..align = Alignment.moderate;
    laws[Law.prisons] = DeepAlignment.moderate;
    nextRngSeed = 3;
    console
      ..injectKey(' ')
      ..injectKey(' ');
    await talkAboutIssues(speaker, target);
    return argumentText();
  }

  test('Portuguese prison argument explains lack of rehabilitation', () async {
    final argument = await talkIn('pt_BR');
    expect(
      argument,
      contains(
        'O sistema prisional não oferece reabilitação às pessoas presas, '
        'por isso, após a soltura, a maioria volta a cometer crimes.',
      ),
    );
  });

  test('English prison argument remains unchanged', () async {
    final argument = await talkIn('en_US');
    expect(
      argument,
      contains(
        "The prison system doesn't help criminals by providing rehabilitation, "
        'so when they get released, they mostly become criminals again.',
      ),
    );
  });
}
