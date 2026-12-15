import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/colors.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

const _plannedActivityTemplate =
    '{member} acted with {squad} instead of carrying out the planned activity.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState();
    makeWorld();
    console.injectedKeys.clear();
    erase();
    move(0, 0);
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  for (final locale in ['pt_BR', 'en_US']) {
    test(
      '$locale planned activity mismatch message wraps completely on two rows',
      () async {
        await LcsI18n.initialize(locale);
        final params = {
          'member': 'Romi Butterman',
          'squad': localizedSquadName('The Liberal Crime Squad'),
        };
        final expected = LcsI18n.processString(
          _plannedActivityTemplate,
          params,
        );
        expect(expected.length, greaterThan(console.width - 1));

        console.mvaddstr(10, 1, 'LATER UI', noTranslate: true);
        showAdvanceDayMessage(
          8,
          1,
          lightGray,
          _plannedActivityTemplate,
          params: params,
        );

        final lines = [_consoleLine(8), _consoleLine(9)];
        expect(
          lines
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty)
              .join(' '),
          equals(expected),
        );
        expect(lines.join(' '), isNot(contains('…')));
        for (final line in lines) {
          expect(line.length, lessThanOrEqualTo(console.width));
        }
        expect(_consoleLine(10), equals(' LATER UI'));
      },
    );

    test(
      '$locale shorter advance-day message clears the wrapped continuation',
      () async {
        await LcsI18n.initialize(locale);
        showAdvanceDayMessage(
          8,
          1,
          lightGray,
          _plannedActivityTemplate,
          params: {
            'member': 'Romi Butterman',
            'squad': localizedSquadName('The Liberal Crime Squad'),
          },
        );
        expect(_consoleLine(9), isNotEmpty);

        showAdvanceDayMessage(8, 1, lightGray, 'Recruiting');

        expect(_consoleLine(8), contains(LcsI18n.tr('Recruiting')));
        expect(_consoleLine(9), isEmpty);
      },
    );

    test('$locale base mode redraw replaces a wrapped daily message', () async {
      await LcsI18n.initialize(locale);
      showAdvanceDayMessage(
        8,
        1,
        lightGray,
        _plannedActivityTemplate,
        params: {
          'member': 'Romi Butterman',
          'squad': localizedSquadName('The Liberal Crime Squad'),
        },
      );
      expect(_consoleLine(9), isNotEmpty);

      pool.clear();
      squads.clear();
      activeSquad = null;
      activeSafehouse = null;
      baseModeOptionsDisplay(null);

      expect(_consoleLine(8), contains(LcsI18n.tr('N - Next Squad')));
      expect(_consoleLine(9), contains(LcsI18n.tr('Z - Next Location')));
      expect(_consoleLine(9), isNot(contains('planejada')));
      expect(_consoleLine(9), isNot(contains('planned activity')));
    });
  }
}
