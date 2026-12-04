import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/hacking.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    await LcsI18n.initialize('pt_BR');
    console.injectedKeys.clear();
    console.lastKey = null;
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  for (final team in [false, true]) {
    test('all major hack results are Portuguese for team=$team', () async {
      final city = City('Seattle, WA', 'SEA', '');
      gameState.cities = [city];
      final district = city.addDistrict('District', 'District');
      final site = Site(SiteType.warehouse, city, district);
      district.sites.add(site);
      Creature hacker(String name) => Creature()
        ..name = name
        ..location = site
        ..rawSkill[Skill.computers] = 100;
      final hackers = [hacker('Faye Zapata'), if (team) hacker('Romi')];
      final messages = <String>{};

      for (var seed = 0; seed < 128; seed++) {
        nextRngSeed = seed;
        erase();
        console.injectKey(' ');
        await doActivityHacking(hackers);
        messages.add(console.buffer[8].map((cell) => cell.glyph).join().trim());
      }

      final expected = team
          ? {
              'Seus hackers obtiveram arquivos de um servidor corporativo.',
              'Seus hackers invadiram uma rede da CIA, causando alarme.',
              'Seus hackers sabotaram a rede de uma empresa de genética.',
              'Seus hackers interceptaram e-mails internos da mídia.',
              'Seus hackers invadiram redes militares e deixaram slogans do LCS.',
              'Seus hackers encontraram informações sobre pesquisas perigosas.',
              'Seus hackers descobriram provas de corrupção judicial.',
            }
          : {
              'Faye Zapata obteve arquivos de um servidor corporativo.',
              'Faye Zapata invadiu uma rede da CIA, causando alarme.',
              'Faye Zapata sabotou a rede de uma empresa de genética.',
              'Faye Zapata interceptou e-mails internos da mídia.',
              'Faye Zapata invadiu redes militares e deixou slogans do LCS.',
              'Faye Zapata encontrou informações sobre pesquisas perigosas.',
              'Faye Zapata descobriu provas de corrupção judicial.',
            };
      expect(messages, equals(expected));
    });
  }
}
