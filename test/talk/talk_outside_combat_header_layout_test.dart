import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/talk/talk_outside_combat.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

Creature _speaker(String name) =>
    Creature.fromId(CreatureTypeIds.collegeStudent, align: Alignment.liberal)
      ..name = name;

Creature _target(Gender gender, Gender assignedAtBirth, int birthYear) =>
    Creature.fromId(CreatureTypeIds.liberalJudge, align: Alignment.liberal)
      ..name = 'Liberal Judge'
      ..gender = gender
      ..genderAssignedAtBirth = assignedAtBirth
      ..birthDate = DateTime(birthYear, 1, 1);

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

  for (final (
        locale,
        speakerName,
        gender,
        assignedAtBirth,
        expected,
        expectedLines,
        forbidden,
      )
      in [
        (
          'pt_BR',
          'Joyce Santiago',
          Gender.nonbinary,
          Gender.male,
          'Joyce Santiago fala com Juiz Liberal '
              '(Não binário, na casa dos 40, pessoa trans):',
          2,
          ['talks to', 'Nonbinary', 'Trans', 'Male'],
        ),
        (
          'pt_BR',
          'Joyce Santiago',
          Gender.male,
          Gender.male,
          'Joyce Santiago fala com Juiz Liberal '
              '(Masculino, na casa dos 40):',
          1,
          ['talks to', 'Male', '40s'],
        ),
        (
          'en_US',
          'Alexandria Butterworth',
          Gender.female,
          Gender.female,
          'Alexandria Butterworth talks to Liberal Judge (40s, Female):',
          1,
          ['fala com', 'Feminino', 'na casa dos'],
        ),
        (
          'en_US',
          'Alexandria Butterworth',
          Gender.nonbinary,
          Gender.male,
          'Alexandria Butterworth talks to Liberal Judge '
              '(40s, Nonbinary, Trans):',
          1,
          ['fala com', 'Não binário', 'pessoa trans'],
        ),
      ]) {
    test(
      '$locale talk header for $gender renders complete at row width',
      () async {
        await LcsI18n.initialize(locale);
        final speaker = _speaker(speakerName);
        final target = _target(gender, assignedAtBirth, 2033);
        console.injectKey('c');

        await talkOutsideCombat(speaker, target);

        final headerLines = <String>[];
        for (var y = 9; y < console.height; y++) {
          final line = _consoleLine(y);
          if (line.trim().isEmpty) break;
          headerLines.add(line);
        }
        final rendered = headerLines
            .map((line) => line.trim())
            .join(' ')
            .replaceAll(RegExp(r'\s+'), ' ');
        final optionsTop = 11 + expectedLines - 1;

        expect(headerLines, hasLength(expectedLines));
        expect(rendered, equals(expected));
        expect(rendered, endsWith('):'));
        for (final fragment in forbidden) {
          expect(rendered, isNot(contains(fragment)));
        }
        expect(_consoleLine(optionsTop).trim(), startsWith('A -'));
        expect(_consoleLine(optionsTop - 1).trim(), isEmpty);
        for (var y = 0; y < console.height; y++) {
          expect(_consoleLine(y).length, lessThanOrEqualTo(console.width));
        }
        expect(
          console.buffer.every((row) => row.length <= console.width),
          isTrue,
        );
      },
    );
  }
}
