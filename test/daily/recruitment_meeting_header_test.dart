import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

Future<String> _meetingHeaderLine({
  required String name,
  required String typeId,
  required String locationName,
  bool videoChat = false,
}) async {
  gameState = GameState();
  ledger.forceSetFunds(1105);
  makeWorld();
  final homeSite = sites.first;
  final localSite = sites.firstWhere((s) => s.type == SiteType.publicPark)
    ..rename(locationName, locationName);
  final remoteSite = sites.firstWhere((s) => s.city != homeSite.city);
  final recruiter =
      Creature.fromId(CreatureTypeIds.collegeStudent, align: Alignment.liberal)
        ..name = 'Kris Barany'
        ..location = homeSite;
  final recruit = Creature.fromId(typeId)
    ..name = name
    ..location = videoChat ? remoteSite : localSite;
  final meeting = completeRecruitMeeting(
    RecruitmentSession(recruit, recruiter),
    recruiter,
  );
  await pumpEventQueue();
  final line = _consoleLine(0);
  console.injectKey('d');
  await meeting;
  return line;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
    erase();
    console.injectedKeys.clear();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  test(
    'Portuguese long recruitment meeting headers keep location and funds apart',
    () async {
      final scenarios = [
        (
          'Stuart Shedd',
          CreatureTypeIds.collegeStudent,
          'Parque Simms',
          false,
          'Parque Simms',
        ),
        (
          'Kelsie Sharpe',
          CreatureTypeIds.bouncer,
          'Desert Eagle Bar & Grill',
          false,
          'Desert Eagle Bar e Grill',
        ),
        ('Osama Talbert', CreatureTypeIds.cop, '', true, 'por videochamada.'),
        (
          'Alberta Roosevelt',
          CreatureTypeIds.collegeStudent,
          'Parque Simms',
          false,
          'Parque Simms',
        ),
      ];

      for (final (name, typeId, locationName, videoChat, expectedLocation)
          in scenarios) {
        final line = await _meetingHeaderLine(
          name: name,
          typeId: typeId,
          locationName: locationName,
          videoChat: videoChat,
        );
        final fundsText = fundsDisplayText();
        final fundsStart = console.width - fundsText.length - 1;

        expect(line, startsWith('Reunião'));
        expect(line, contains(name), reason: name);
        expect(line, contains(expectedLocation), reason: name);
        expect(line, isNot(contains('…')), reason: name);
        expect(line, isNot(contains('…Dinheiro')), reason: name);
        expect(line.length, lessThanOrEqualTo(console.width), reason: name);
        expect(
          console.buffer[0][fundsStart - 1].glyph,
          equals(' '),
          reason: name,
        );
        expect(
          console.buffer[0]
              .sublist(fundsStart, fundsStart + fundsText.length)
              .map((character) => character.glyph)
              .join(),
          equals(fundsText),
          reason: name,
        );
      }
    },
  );

  test(
    'extreme Portuguese meeting headers still fit beside the funds cell',
    () async {
      final line = await _meetingHeaderLine(
        name: 'Mercedes Kwokaaaaaaaaaaaaaaaaaaa',
        typeId: CreatureTypeIds.highschoolDropout,
        locationName:
            'Loja de Departamentos de Buckman com Nome Muito Comprido',
      );
      final fundsText = fundsDisplayText();
      final fundsStart = console.width - fundsText.length - 1;

      expect(line.length, lessThanOrEqualTo(console.width));
      expect(console.buffer[0][fundsStart - 1].glyph, equals(' '));
      expect(
        console.buffer[0]
            .sublist(fundsStart, fundsStart + fundsText.length)
            .map((character) => character.glyph)
            .join(),
        equals(fundsText),
      );
    },
  );
}
