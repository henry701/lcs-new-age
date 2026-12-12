import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    mode = GameMode.site;
    final city = City('Seattle, WA', 'SEA', '');
    gameState.cities = [city];
    final district = city.addDistrict('District', 'District');
    final site = Site(SiteType.nursingHome, city, district);
    district.sites.add(site);
    activeSite = site;
    final team = Squad();
    squads.add(team);
    activeSquad = team;
    final helper = Creature()..name = 'Kris';
    for (final skill in Skill.values) {
      helper.rawSkill[skill] = 8;
    }
    pool.add(helper);
    team.members.add(helper);
    locx = 35;
    locy = 10;
    locz = 0;
    siteAlarm = false;
    await LcsI18n.initialize('pt_BR');
    console.injectedKeys.clear();
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  test('loneliness uses language that agrees for either patient gender', () {
    for (final name in ['Alison Cross', 'Angelo Kennedy']) {
      expect(
        LcsI18n.processString(
          '{firstLast} is lonely and feels isolated here.',
          {'firstLast': name},
        ),
        '$name sente solidão e isolamento aqui.',
      );
    }
  });

  test('a happy patient has no superfluous article before the pronoun', () {
    for (final pronoun in ['ela', 'ele']) {
      expect(
        LcsI18n.processString(
          "{helper} sits and talks with {first}. It's nice to see {him} happy.",
          {'helper': 'Kris', 'first': 'Alison', 'him': pronoun},
        ),
        'Kris senta-se e fala com Alison. É bom ver $pronoun feliz.',
      );
    }
  });

  test('patient theft and verbal abuse use natural prepositions', () {
    for (final pronoun in ['ela', 'ele', 'elu']) {
      expect(
        LcsI18n.processString(
          '{first} confides in {helper} that one of the aides steals from {him}.',
          {'first': 'Alison', 'helper': 'Kris', 'him': pronoun},
        ),
        'Alison conta a Kris que um assessor furta bens pertencentes a $pronoun.',
      );
      expect(
        LcsI18n.processString(
          '{helper} talks with {first} and learns the aides verbally abuse {him}.',
          {'first': 'Alison', 'helper': 'Kris', 'him': pronoun},
        ),
        'Kris conversa com Alison e descobre que os assessores dirigem ofensas verbais a $pronoun.',
      );
    }
  });

  test('real theft scenes render correct patient pronouns', () async {
    final found = <String>{};
    for (var x = 33; x <= 40 && found.length < 2; x++) {
      locx = x;
      for (var seed = 0; seed < 128 && found.length < 2; seed++) {
        nextRngSeed = seed;
        currentTile.special = TileSpecial.nursingHomePatient;
        console.injectedKeys.clear();
        console
          ..injectKey(' ')
          ..injectKey(' ');
        erase();
        await specialNursingHomePatient();
        final output = console.buffer
            .map((row) => row.map((cell) => cell.glyph).join())
            .join('\n')
            .replaceAll(RegExp(r'\s+'), ' ');
        if (output.contains('furta bens pertencentes a')) {
          for (final pronoun in ['ela', 'ele']) {
            if (output.contains('pertencentes a $pronoun.')) {
              found.add(pronoun);
            }
          }
          expect(output, isNot(contains('rouba de ela')));
          expect(output, isNot(contains('rouba de ele')));
        }
      }
    }
    expect(found, {'ela', 'ele'});
  });

  test('English patient dialogue remains unchanged', () async {
    await LcsI18n.initialize('en_US');
    expect(
      LcsI18n.processString(
        '{first} confides in {helper} that one of the aides steals from {him}.',
        {'first': 'Alison', 'helper': 'Kris', 'him': 'her'},
      ),
      'Alison confides in Kris that one of the aides steals from her.',
    );
  });

  test(
    'a real patient encounter displays the loneliness translation',
    () async {
      var found = false;
      for (var seed = 0; seed < 128; seed++) {
        nextRngSeed = seed;
        currentTile.special = TileSpecial.nursingHomePatient;
        console.injectedKeys.clear();
        console
          ..injectKey(' ')
          ..injectKey(' ');
        erase();
        await specialNursingHomePatient();
        final output = console.buffer
            .map((row) => row.map((cell) => cell.glyph).join())
            .join('\n');
        if (output.contains('solidão e isolamento')) {
          found = true;
          expect(output, isNot(contains('sozinho e se sente isolado')));
          break;
        }
      }
      expect(found, isTrue, reason: 'A loneliness scene must be rendered');
    },
  );
}
