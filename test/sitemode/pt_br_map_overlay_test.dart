import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';

import '../test_support.dart';

String _line(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    final city = City('Seattle, WA', 'SEA', '');
    gameState.cities = [city];
    final district = city.addDistrict('Comércio', 'Comércio');
    activeSite = Site(SiteType.warehouse, city, district);
    for (final tile in levelMap.all) {
      tile.known = false;
    }
    locx = 0;
    locy = 0;
    locz = 0;
    erase();
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(() {
    activeSite = null;
    LcsI18n.reset();
    erase();
  });

  test('full map overlay clears stale controls and reserves a prompt row', () {
    mvaddstr(1, 0, 'STALE ROSTER');
    mvaddstr(23, 0, 'W,A,D,X:Mover');

    showFullSiteMap();

    expect(_line(1), isNot(contains('STALE ROSTER')));
    expect(_line(23), isNot(contains('W,A,D,X:Mover')));
    expect(_line(24), contains('Pressione qualquer tecla para continuar.'));
  });

  test('localized site special labels fit full and compact map overlays', () {
    final squad = Squad.temporary();
    gameState.lcs.squads.add(squad);
    activeSquad = squad;
    locx = 0;
    locy = 0;
    locz = 0;
    final tile = levelMap[locx][locy][locz]
      ..known = true
      ..special = TileSpecial.policeStationLockup;

    printSiteMap(locx, locy, locz);
    expect(_line(24), contains('Sala de Detenção da Polícia'));
    expect(_line(24).length, lessThanOrEqualTo(console.width));

    erase();
    printSiteMapSmall(locx, locy, locz);
    expect(_line(23), contains('Sala de Detenção da Po…'));
    expect(_line(23).length, lessThanOrEqualTo(console.width));

    tile.special = TileSpecial.none;
  });

  test('lab equipment labels render complete on both map layouts', () async {
    final squad = Squad.temporary();
    gameState.lcs.squads.add(squad);
    activeSquad = squad;
    locx = 0;
    locy = 0;
    locz = 0;
    final tile = levelMap[locx][locy][locz]
      ..known = true
      ..special = TileSpecial.labEquipment;

    expect(LcsI18n.tr('Lab Equipment'), 'Equip. de Laboratório');

    printSiteMap(locx, locy, locz);
    expect(_line(24), contains('Equip. de Laboratório'));
    expect(_line(24), isNot(contains('…')));
    expect(_line(24).length, lessThanOrEqualTo(console.width));

    erase();
    printSiteMapSmall(locx, locy, locz);
    final compactTop = _line(11);
    final compactBottom = _line(22);
    expect(
      compactTop.substring(55, 80),
      '\u250C${''.padRight(23, '\u2500')}\u2510',
    );
    expect(
      compactBottom.substring(55, 80),
      '\u2514${''.padRight(23, '\u2500')}\u2518',
    );
    expect(_line(23), contains('Equip. de Laboratório'));
    expect(_line(23), isNot(contains('…')));
    expect(_line(23).length, lessThanOrEqualTo(console.width));

    await LcsI18n.initialize('en_US');
    expect(LcsI18n.tr('Lab Equipment'), 'Lab Equipment');

    erase();
    printSiteMap(locx, locy, locz);
    expect(_line(24), contains('Lab Equipment'));
    expect(_line(24), isNot(contains('…')));
    expect(_line(24).length, lessThanOrEqualTo(console.width));

    erase();
    printSiteMapSmall(locx, locy, locz);
    expect(_line(23), contains('Lab Equipment'));
    expect(_line(23), isNot(contains('…')));
    expect(_line(23).length, lessThanOrEqualTo(console.width));

    tile.special = TileSpecial.none;
  });

  test('safe labels are translated on both map layouts', () {
    final squad = Squad.temporary();
    gameState.lcs.squads.add(squad);
    activeSquad = squad;
    final tile = levelMap[locx][locy][locz]..known = true;

    for (final special in [
      TileSpecial.ceoSafe,
      TileSpecial.corporateFiles,
      TileSpecial.nursingHomeFiles,
      TileSpecial.insuranceFiles,
    ]) {
      tile.special = special;
      erase();
      printSiteMap(locx, locy, locz);
      expect(_line(24), contains('Cofre'), reason: '$special full');

      erase();
      printSiteMapSmall(locx, locy, locz);
      expect(_line(23), contains('Cofre'), reason: '$special compact');
    }
    tile.special = TileSpecial.none;
  });

  test('site special labels avoid the Portuguese command legend', () {
    mode = GameMode.site;
    final squad = Squad.temporary();
    gameState.lcs.squads.add(squad);
    activeSquad = squad;
    locx = 0;
    locy = 0;
    locz = 0;
    levelMap[locx][locy][locz]
      ..known = true
      ..special = TileSpecial.displayCase;

    move(23, 1);
    for (final (key, label) in [
      ('W', 'W,A,D,X - Move, '),
      ('G', 'G - Get, '),
      ('M', 'M - Map, '),
      ('E', 'E - Equip, '),
      ('S', 'S - Stall, '),
      ('L', 'L - Load, '),
      ('O', 'O - Order, '),
      ('U', 'U - Use, '),
    ]) {
      addInlineOptionTextWrapped(
        key,
        label,
        leftMargin: 1,
        rightMargin: 1,
        compactLayout: true,
      );
    }
    addstr('?', noTranslate: true);

    printSiteMapSmall(locx, locy, locz);

    expect(_line(23), contains('L:Carregar'));
    expect(_line(23), isNot(contains('CarregaVitrine')));
    expect(_line(22), contains('Vitrine'));
    expect(_line(23).length, lessThanOrEqualTo(console.width));
    expect(_line(24).length, lessThanOrEqualTo(console.width));

    levelMap[locx][locy][locz].special = TileSpecial.none;
  });
}
