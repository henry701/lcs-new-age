import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/politics.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  setUp(() async {
    gameState = GameState();
    await LcsI18n.initialize('pt_BR');
    erase();
  });
  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  for (final gender in [Gender.male, Gender.female, Gender.nonbinary]) {
    for (final (oldAlignment, expected, english) in [
      (
        DeepAlignment.archConservative,
        'políticas conservadoras',
        'Conservative policies',
      ),
      (DeepAlignment.conservative, 'políticas moderadas', 'moderate policies'),
      (DeepAlignment.moderate, 'políticas liberais', 'Liberal policies'),
      (
        DeepAlignment.liberal,
        'políticas liberais de elite',
        'Elite Liberal policies',
      ),
    ]) {
      for (final locale in ['pt_BR', 'en_US']) {
        test(
          'presidential policy news: $locale, $gender, $oldAlignment',
          () async {
            await LcsI18n.initialize(locale);
            final city = City('Washington', 'DC', '');
            gameState.cities.add(city);
            final district = city.addDistrict('Government', 'Government');
            district.sites.add(Site(SiteType.whiteHouse, city, district));
            for (final office in Exec.values) {
              politics.exec[office] = DeepAlignment.eliteLiberal;
            }
            politics.exec[Exec.vicePresident] = oldAlignment;
            politics.execName[Exec.vicePresident] = FullName(
              'Pat',
              '',
              'Quincey',
              gender,
            );
            politics.senate.fillRange(0, politics.senate.length, oldAlignment);
            politics.house.fillRange(0, politics.house.length, oldAlignment);
            final president = uniqueCreatures.president..gender = gender;
            console.keyEvent(
              KeyDownEvent(
                physicalKey: PhysicalKeyboardKey.enter,
                logicalKey: LogicalKeyboardKey.enter,
                timeStamp: Duration.zero,
              ),
            );
            await sleeperRecruit(president, {});
            final rendered = console.buffer
                .map((row) => row.map((c) => c.glyph).join().trim())
                .join(' ')
                .replaceAll(RegExp(r'\s+'), ' ');
            expect(
              politics.exec[Exec.vicePresident],
              DeepAlignment.values[oldAlignment.index + 1],
            );
            expect(
              rendered,
              contains(
                locale == 'pt_BR'
                    ? 'Vice-Presidente Quincey concordou em adotar $expected'
                    : 'Vice President Quincey has agreed to adopt $english',
              ),
            );
            expect(rendered, isNot(contains('(pol.)')));
          },
        );
      }
    }
  }
}
