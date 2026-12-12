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

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  setUpAll(loadCpcGraphics);

  setUp(() async {
    gameState = GameState();
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
    console.injectedKeys.clear();
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  Future<String> article(List<Drama> drama) async {
    final city = City('Seattle, WA', 'SEA', 'Test city');
    gameState.cities.add(city);
    final district = District('Industrial', 'Industrial', city.id, area: 1);
    city.districts.add(district);
    final site = Site(SiteType.dirtyIndustry, city, district);
    district.sites.add(site);
    final story = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..publication = Publication.liberalGuardian
      ..loc = site
      ..drama = drama;
    console.injectKey('Enter');
    await displayStory(story, null);
    return story.body.replaceAll(RegExp(r'\s+'), ' ');
  }

  testWidgets('Guardian factory action uses an active Portuguese predicate', (
    tester,
  ) async {
    final body = await article([
      Drama.brokeFactoryEquipment,
      Drama.unlockedDoor,
    ]);
    expect(body, contains('danificou a infraestrutura inimiga'));
    expect(body, contains('arrombou fechaduras'));
    expect(body, isNot(contains('infraestrutura inimiga danificada')));
  });

  testWidgets('Guardian combines factory destruction and other actions', (
    tester,
  ) async {
    final body = await article([
      Drama.stoleSomething,
      Drama.brokeFactoryEquipment,
      Drama.unlockedDoor,
    ]);
    expect(
      body,
      contains('liberou recursos inimigos, danificou a infraestrutura inimiga'),
    );
    expect(body, contains('arrombou fechaduras'));
  });

  testWidgets('English factory action remains unchanged', (tester) async {
    await LcsI18n.setLocale('en_US');
    final body = await article([
      Drama.brokeFactoryEquipment,
      Drama.unlockedDoor,
    ]);
    expect(body, contains('damaged enemy infrastructure'));
    expect(body, contains('picked locks'));
  });
}
