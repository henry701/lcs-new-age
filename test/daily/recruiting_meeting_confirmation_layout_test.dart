import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/daily/activities/recruiting.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

Creature _recruiter(String name) =>
    Creature.fromId(CreatureTypeIds.collegeStudent, align: Alignment.liberal)
      ..name = name;

Creature _meetTarget(Gender gender) =>
    Creature.fromId(CreatureTypeIds.liberalJudge, align: Alignment.liberal)
      ..name = 'Liberal Judge'
      ..gender = gender
      ..genderAssignedAtBirth = gender
      ..birthDate = DateTime(2023, 1, 1);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState()..date = DateTime(2073, 2, 10);
    makeWorld();
    console.injectedKeys.clear();
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  for (final (locale, recruiterName, gender, expected) in [
    (
      'pt_BR',
      'Joyce Santiago',
      Gender.male,
      'Joyce Santiago conseguiu marcar um encontro com Juiz Liberal, '
          '(Masculino, na casa dos 50).',
    ),
    (
      'pt_BR',
      'Joyce Santiago',
      Gender.female,
      'Joyce Santiago conseguiu marcar um encontro com Juiz Liberal, '
          '(Feminino, na casa dos 50).',
    ),
    (
      'en_US',
      'Alexandria Butterworth',
      Gender.male,
      'Alexandria Butterworth managed to set up a meeting with Liberal Judge '
          '(50s, Male).',
    ),
    (
      'en_US',
      'Alexandria Butterworth',
      Gender.female,
      'Alexandria Butterworth managed to set up a meeting with Liberal Judge '
          '(50s, Female).',
    ),
  ]) {
    test(
      '$locale $gender recruitment meeting confirmation keeps age and closing punctuation',
      () async {
        await LcsI18n.initialize(locale);
        expect(expected.length, greaterThan(console.width));

        printRecruitMeetingConfirmation(
          _recruiter(recruiterName),
          _meetTarget(gender),
        );

        final visibleLines = [
          for (var y = 11; y < console.height; y++)
            if (_consoleLine(y).isNotEmpty) _consoleLine(y),
        ];
        final rendered = visibleLines.join(' ');

        expect(visibleLines, hasLength(2));
        expect(rendered, equals(expected));
        expect(rendered, anyOf(contains('dos 50'), contains('50s')));
        expect(rendered, endsWith(').'));
        expect(
          visibleLines.every((line) => line.length <= console.width),
          isTrue,
        );
        expect(
          console.buffer.every((row) => row.length <= console.width),
          isTrue,
        );
      },
    );
  }
}
