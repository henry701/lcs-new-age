import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String _line(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trim();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    gameState = GameState();
    makeWorld();
    ledger.forceSetFunds(100);
    console.injectedKeys.clear();
    erase();
  });
  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  for (final scenario in [
    (
      'pt_BR',
      'Romi Butterman',
      'Romi Butterman compartilha um documento de política Liberal investigando decisões judiciais.',
      20,
    ),
    (
      'en_US',
      'Alexandria Butterman',
      'Alexandria Butterman shares a Liberal policy paper inquiring into judicial decisions.',
      20,
    ),
    (
      'en_US',
      'Ana',
      'Ana shares a Liberal policy paper inquiring into judicial decisions.',
      19,
    ),
  ]) {
    test(
      '${scenario.$1} recruitment material for ${scenario.$2} leaves room for the result',
      () async {
        await LcsI18n.initialize(scenario.$1);
        final recruiter =
            Creature.fromId(
                CreatureTypeIds.collegeStudent,
                align: Alignment.liberal,
              )
              ..name = scenario.$2
              ..location = sites.first
              ..base = sites.first;
        final recruit = Creature.fromId(CreatureTypeIds.corporateManager)
          ..name = 'Delilah Usher'
          ..location = sites.first;
        final session = RecruitmentSession(recruit, recruiter);
        final meeting = completeRecruitMeeting(session, recruiter);
        await pumpEventQueue();
        reseedRNG(seed: 50);
        console.injectKey('a');
        await pumpEventQueue();
        expect(
          [_line(18), _line(19)].where((line) => line.isNotEmpty).join(' '),
          scenario.$3,
        );
        expect(ledger.funds, 50);
        console.injectKey('Enter');
        await pumpEventQueue();
        expect(_line(scenario.$4), contains('Delilah Usher'));
        expect(_line(scenario.$4 + 1), isNotEmpty);
        console.injectKey('Enter');
        await meeting;
      },
    );
  }
}
