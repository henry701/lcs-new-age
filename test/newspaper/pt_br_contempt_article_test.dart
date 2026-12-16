import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

MajorEventContent _contemptContent({
  required int seed,
  Publication publication = Publication.herald,
}) {
  final story = NewsStory.unpublished(NewsStories.majorEvent)
    ..publication = publication
    ..liberalSpin = true;
  reseedRNG(seed: seed);
  return generateMajorEventContent(View.justices, true, story);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    laws[Law.freeSpeech] = DeepAlignment.moderate;
    erase();
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  test('pt_BR IN CONTEMPT uses an article before the prostitute label', () {
    final body = _contemptContent(seed: 7).storyText!;

    expect(body, contains('depois de ser pego com uma prostituta.'));
    expect(body, isNot(contains('com prostituta')));
    expect(body, isNot(contains('{')));
  });

  test(
    'pt_BR IN CONTEMPT uses a masculine article before the censored label',
    () {
      laws[Law.freeSpeech] = DeepAlignment.archConservative;
      final body = _contemptContent(seed: 7).storyText!;

      expect(body, contains('depois de ser pego com um funcionário público.'));
      expect(body, isNot(contains('com [funcionário')));
      expect(body, isNot(contains('[civil servant]')));
      expect(body, isNot(contains('[')));
      expect(body, isNot(contains('{')));
    },
  );

  test(
    'pt_BR IN CONTEMPT keeps the uncensored label for eliteLiberal papers',
    () {
      laws[Law.freeSpeech] = DeepAlignment.archConservative;
      final body = _contemptContent(
        seed: 7,
        publication: Publication.liberalGuardian,
      ).storyText!;

      expect(body, contains('depois de ser pego com uma prostituta.'));
      expect(body, isNot(contains('funcionário público')));
    },
  );

  test('pt_BR IN CONTEMPT preserves the sarcastic segregation quote', () {
    MajorEventContent? quoteArticle;
    for (var seed = 1; seed <= 200; seed++) {
      final content = _contemptContent(seed: seed);
      if (content.storyText!.contains('a segregação')) {
        quoteArticle = content;
        break;
      }
    }
    expect(quoteArticle, isNotNull);

    final body = quoteArticle!.storyText!;
    expect(
      body,
      contains(
        'declarou que "a segregação não era tão má ideia assim como todo '
        'mundo quer fazer parecer hoje em dia",',
      ),
    );
    expect(
      body,
      isNot(contains('a segregação não era a má ideia que todo mundo diz')),
    );
    expect(body, isNot(contains('{')));

    final openingParagraph = body.split('&r').first;
    addparagraph(11, 1, openingParagraph, noTranslate: true);
    for (final line in console.buffer) {
      final text = line.map((character) => character.glyph).join().trimRight();
      expect(strLenX(text), lessThanOrEqualTo(console.width), reason: text);
    }
  });

  test('English IN CONTEMPT retains the article-bearing labels', () async {
    await LcsI18n.setLocale('en_US');
    final uncensored = _contemptContent(seed: 7).storyText!;
    expect(uncensored, contains('caught with a prostitute.'));
    expect(uncensored, isNot(contains('uma prostituta')));
    expect(uncensored, isNot(contains('{')));

    laws[Law.freeSpeech] = DeepAlignment.archConservative;
    final censored = _contemptContent(seed: 7).storyText!;
    expect(censored, contains('caught with a [civil servant].'));
    expect(censored, isNot(contains('funcionário público')));
    expect(censored, isNot(contains('{')));
  });

  test('English IN CONTEMPT retains the original segregation quote', () async {
    await LcsI18n.setLocale('en_US');
    MajorEventContent? quoteArticle;
    for (var seed = 1; seed <= 200; seed++) {
      final content = _contemptContent(seed: seed);
      if (content.storyText!.contains('Segregation')) {
        quoteArticle = content;
        break;
      }
    }
    expect(quoteArticle, isNotNull);

    expect(
      quoteArticle!.storyText,
      contains(
        'stated that, "Segregation wasn\'t the bad idea everybody makes it '
        'out to be these days",',
      ),
    );
  });
}
