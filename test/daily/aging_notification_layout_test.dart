import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import '../test_support.dart';

String _line(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    gameState = GameState();
    makeWorld();
    gameState.date = DateTime(2072, 12, 20);
    erase();
  });
  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  for (final locale in ['pt_BR', 'en']) {
    test(
      '$locale birthday notices replace the recruitment menu and each other',
      () async {
        await LcsI18n.initialize(locale);
        final recruiter =
            Creature.fromId(
                CreatureTypeIds.collegeStudent,
                align: Alignment.liberal,
              )
              ..name = 'Recruiter'
              ..location = sites.first
              ..base = sites.first;
        final recruit = Creature.fromId(CreatureTypeIds.collegeStudent)
          ..name = 'Leonard'
          ..workLocation = sites.first;
        final first = Creature.fromId(CreatureTypeIds.collegeStudent)
          ..name = 'Xenia McAdams'
          ..birthDate = DateTime(2047, 12, 21);
        final second = Creature.fromId(CreatureTypeIds.collegeStudent)
          ..name = 'Mia'
          ..birthDate = DateTime(2050, 12, 21);
        pool.addAll([first, second]);

        console.injectKey('b');
        await sleeperizePrompt(recruit, recruiter, 6);
        expect(recruit.sleeperAgent, isTrue);
        expect(_line(8), isNotEmpty);

        final aging = ageThings();
        await pumpEventQueue();
        expect(
          _line(8),
          locale == 'pt_BR'
              ? ' Xenia McAdams agora tem 25 anos.'
              : ' Xenia McAdams is now 25 years old.',
        );
        expect(_line(9), isEmpty);
        console.injectKey('Enter');
        await pumpEventQueue();
        expect(
          _line(8),
          locale == 'pt_BR'
              ? ' Mia agora tem 22 anos.'
              : ' Mia is now 22 years old.',
        );
        expect(recruit.sleeperAgent, isTrue);
        console.injectKey('Enter');
        await aging;
      },
    );
  }
}
