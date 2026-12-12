import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
    reseedRNG(seed: 20261204);
  });
  tearDown(LcsI18n.reset);

  test('generated book titles agree with feminine and masculine nouns', () {
    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = Publication.herald;
    final regex = RegExp(
      r'\be (o|a) (Misterioso|Misteriosa|Mágico|Mágica|Dourado|Dourada|Invisível|Maravilhoso|Maravilhosa|Incrível|Secreto|Secreta) (Escola|Castelo|Floresta|Mago|Coisa|Objeto|Amigo)\b',
    );
    const feminine = {'Escola', 'Floresta', 'Coisa'};
    const invariable = {'Invisível', 'Incrível'};
    final seen = <String>{};
    final combinations = <String>{};
    for (var i = 0; i < 1000; i++) {
      final body = generateMajorEventContent(
        View.freeSpeech,
        true,
        story,
      ).storyText!;
      final match = regex.firstMatch(body);
      expect(match, isNotNull, reason: body);
      final article = match!.group(1)!;
      final adjective = match.group(2)!;
      final noun = match.group(3)!;
      final isFeminine = feminine.contains(noun);
      expect(article, isFeminine ? 'a' : 'o', reason: match.group(0));
      if (!invariable.contains(adjective)) {
        expect(
          adjective.endsWith(isFeminine ? 'a' : 'o'),
          isTrue,
          reason: match.group(0),
        );
      }
      seen.add(noun);
      combinations.add("$noun/$adjective");
    }
    expect(seen, hasLength(7));
    expect(combinations, hasLength(49));
  });

  test('English generated titles retain the original construction', () async {
    await LcsI18n.setLocale('en_US');
    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = Publication.herald;
    for (var i = 0; i < 30; i++) {
      final body = generateMajorEventContent(
        View.freeSpeech,
        true,
        story,
      ).storyText!;
      expect(
        body,
        matches(
          RegExp(
            r'\band the (Mysterious|Magical|Golden|Invisible|Wondrous|Amazing|Secret) (School|Castle|Forest|Wizard|Thing|Object|Friend)\b',
          ),
        ),
      );
    }
  });
}
