import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/district.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/display_news.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/saveload/load_cpc_images.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String row(int y) => console.buffer[y].map((c) => c.glyph).join();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await ensureGameDataLoaded();
    await loadCpcGraphics();
  });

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

  test('single-word lines wrap without filling non-existent gaps', () {
    displayNewsStory(
      'abcdefghij xxxxx',
      List.filled(25, 1),
      List.filled(25, 12),
      0,
      null,
    );

    expect(row(0).substring(1, 13), 'abcdefghij  ');
    expect(row(1).substring(1, 13), 'xxxxx       ');
  });

  test('words longer than a column fit without overwriting its neighbors', () {
    displayNewsStory(
      'abcdefghijklmnop xxxxx',
      List.filled(25, 1),
      List.filled(25, 12),
      0,
      null,
    );

    expect(row(0).substring(1, 13), 'abcdefghijkl');
    expect(row(1).substring(1, 13), 'mnop xxxxx  ');
    expect(row(0)[13], ' ');
    expect(row(1)[13], ' ');
  });

  test('inline colors do not count against the width of a long word', () {
    displayNewsStory(
      '&Rabcdefghijklmnop&x xxxxx',
      List.filled(25, 1),
      List.filled(25, 12),
      0,
      null,
    );

    expect(row(0).substring(1, 13), 'abcdefghijkl');
    expect(row(1).substring(1, 13), 'mnop xxxxx  ');
    expect(row(0)[13], ' ');
  });

  test('runs of spaces cannot trap justification without eligible gaps', () {
    displayNewsStory(
      '    abcdefghij',
      List.filled(25, 1),
      List.filled(25, 12),
      0,
      null,
    );

    expect(row(1).substring(1, 13).trim(), 'abcdefghij');
  });

  testWidgets('a real animal rescue report renders with seed 612', (
    tester,
  ) async {
    final city = City('Los Angeles, CA', 'LA', 'Test city');
    gameState.cities.add(city);
    addTearDown(() => gameState.cities.remove(city));
    final district = District('Shopping', 'Shopping', city.id, area: 1);
    city.districts.add(district);
    final site = Site(SiteType.warehouse, city, district);
    district.sites.add(site);
    reseedRNG(seed: 612);
    console.injectKey('Enter');
    final story = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..publication = Publication.times
      ..page = 40
      ..loc = site
      ..drama = [Drama.freeRabbits, Drama.unlockedDoor];

    await displayStory(story, null);

    expect(story.body, contains('animais de laboratório'));
    expect(story.body, contains('entrada ilegal'));
  });
}
