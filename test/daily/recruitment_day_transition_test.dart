import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';
import 'package:lcs_new_age/title_screen/launch_game.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:pixel_snap/material.dart' show MaterialApp, RichText;
import 'package:shared_preferences/shared_preferences.dart';

import '../test_support.dart';

class _DiscardAutosaves extends Fake implements GameStorage {
  @override
  Future<void> init() async {}

  @override
  Future<void> saveGame(SaveFile saveFile) async {}

  @override
  Future<void> updateLastGameId(String gameId) async {}
}

void _startDay() {
  reseedRNG(seed: 0);
  gameState = GameState()..date = DateTime(2071, 10, 4);
  makeWorld();
  final site = sites.firstWhere((s) => s.type == SiteType.apartment)
    ..controller = SiteController.lcs;
  final squad = Squad()..name = 'Seattle';
  squads.add(squad);
  activeSquad = squad;
  final recruiter =
      Creature.fromId(CreatureTypeIds.collegeStudent, align: Alignment.liberal)
        ..name = 'Cecil Earle'
        ..location = site
        ..base = site
        ..birthDate = DateTime(2049, 1, 1)
        ..squad = squad;
  pool.add(recruiter);
  final recruit = Creature.fromId(CreatureTypeIds.collegeStudent)
    ..name = 'Robbie Singh'
    ..location = site;
  recruitmentSessions.add(RecruitmentSession(recruit, recruiter));
}

Future<void> _checkTransition(
  WidgetTester tester,
  LogicalKeyboardKey choice, {
  required bool withNews,
}) async {
  if (withNews) {
    NewsStory.prepare(NewsStories.majorEvent).view = View.housing;
  }
  final widget = ConsoleWidget(console, key: ConsoleWidget.globalKey);
  await tester.pumpWidget(MaterialApp(home: widget));
  widget.requestFocus();
  final game = baseMode();
  await tester.pumpAndSettle();

  String screen() {
    expect(
      console.buffer
          .expand((row) => row)
          .any(
            (cell) =>
                cell.glyph.trim().isNotEmpty &&
                cell.foreground != cell.background,
          ),
      isTrue,
      reason: 'The game must display visible text while awaiting input.',
    );
    return tester.widget<RichText>(find.byType(RichText)).text.toPlainText();
  }

  Future<void> press(LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  expect(screen(), contains(LcsI18n.tr('W - Wait a day')));
  await press(LogicalKeyboardKey.keyW);
  expect(screen(), contains('Robbie Singh'));
  expect(screen(), contains(LcsI18n.tr('D - Break off the meetings.')));
  if (choice == LogicalKeyboardKey.keyB) {
    await press(choice);
    expect(screen().split('\n')[18], contains('Cecil Earle'));
    await press(LogicalKeyboardKey.enter);
    expect(screen().split('\n')[19], contains('Robbie Singh'));
  }

  // Keep random news independent of world generation and meeting rolls.
  reseedRNG(seed: 1);
  final breakOff = choice == LogicalKeyboardKey.keyD;
  await press(breakOff ? choice : LogicalKeyboardKey.enter);
  if (breakOff) expect(recruitmentSessions, isEmpty);
  expect(gameState.date, DateTime(2071, 10, 5));
  final date = LcsI18n.currentLocale == 'pt_BR'
      ? '5 de out de 2071'
      : 'Oct 5, 2071';
  if (withNews) {
    expect(screen(), contains(date));
    expect(
      screen(),
      contains(LcsI18n.currentLocale == 'pt_BR' ? 'habitação' : 'housing'),
    );
    expect(screen(), isNot(contains('Cecil Earle')));
    await press(LogicalKeyboardKey.enter);
    expect(gameState.newsArchive, hasLength(1));
  }
  expect(screen(), contains(date));
  expect(screen(), contains('Cecil Earle'));
  expect(screen(), contains(LcsI18n.tr('W - Wait a day')));
  expect(screen(), isNot(contains('Robbie Singh')));
  expect(activeSquad!.members, [pool.single]);

  final exit = expectLater(game, throwsA(isA<EndGameException>()));
  await press(LogicalKeyboardKey.keyX);
  await exit;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initStorage(storage: _DiscardAutosaves());
    await ensureGameDataLoaded();
    await loadCpcGraphics();
  });
  tearDown(() {
    console.flush = () {};
    LcsI18n.reset();
    erase();
  });

  for (final locale in ['pt_BR', 'en_US']) {
    group(locale, () {
      setUp(() async {
        await LcsI18n.initialize(locale);
        _startDay();
      });

      for (final choice in [LogicalKeyboardKey.keyD, LogicalKeyboardKey.keyB]) {
        for (final withNews in [false, true]) {
          testWidgets(
            '${choice.keyLabel} returns to the squad ${withNews ? "after the news" : "directly"}',
            (tester) => _checkTransition(tester, choice, withNews: withNews),
            variant: TargetPlatformVariant.only(TargetPlatform.linux),
          );
        }
      }
    });
  }
}
