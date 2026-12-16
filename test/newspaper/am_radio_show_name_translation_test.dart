import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

const _portugueseTitles = [
  ('Straight', 'Talk', 'Conversa Direta'),
  ('Straight', 'Chat', 'Bate-papo Direto'),
  ('Straight', 'Discussion', 'Discussão Direta'),
  ('Real', 'Talk', 'Conversa Real'),
  ('Real', 'Chat', 'Bate-papo Real'),
  ('Real', 'Discussion', 'Discussão Real'),
  ('True', 'Talk', 'Conversa Verdadeira'),
  ('True', 'Chat', 'Bate-papo Verdadeiro'),
  ('True', 'Discussion', 'Discussão Verdadeira'),
];

MajorEventContent _amRadioArticle(int seed) {
  reseedRNG(seed: seed);
  final story = NewsStory.unpublished(NewsStories.majorEvent)
    ..publication = Publication.herald
    ..view = View.amRadio
    ..liberalSpin = true;
  return generateMajorEventContent(View.amRadio, true, story);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    laws[Law.freeSpeech] = DeepAlignment.eliteLiberal;
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(LcsI18n.reset);

  test('AM radio titles use the noun form of show in Portuguese', () {
    expect(localizedAmRadioShowName('Morning', 'Show'), 'Programa Matinal');
    expect(localizedAmRadioShowName('Talk', 'Show'), 'Programa de Conversa');
    expect(localizedAmRadioShowName('Radio', 'Show'), 'Programa de Rádio');
  });

  test('AM radio show adjectives agree with every Portuguese noun', () {
    for (final (adjective, noun, expectedTitle) in _portugueseTitles) {
      expect(
        localizedAmRadioShowName(adjective, noun),
        expectedTitle,
        reason: '$adjective $noun',
      );
    }
  });

  test('AM radio title localization preserves English titles', () async {
    await LcsI18n.setLocale('en_US');

    expect(localizedAmRadioShowName('Morning', 'Show'), 'Morning Show');
    for (final (adjective, noun, _) in _portugueseTitles) {
      expect(
        localizedAmRadioShowName(adjective, noun),
        '$adjective $noun',
        reason: '$adjective $noun',
      );
    }
  });

  test('pt_BR AM IMPLOSION article renders syndicated show titles', () {
    final expectedTitles = {
      for (final (_, _, title) in _portugueseTitles) title,
    };
    final seenTitles = <String>{};

    for (var seed = 1; seed <= 300 && seenTitles.length < 9; seed++) {
      final body = _amRadioArticle(seed).storyText!;
      expect(body, contains('durante o programa de rádio sindicado "'));
      expect(body, isNot(contains('sindicalizado')));
      expect(body, isNot(contains('Conversa Verdadeiro')));
      expect(body, isNot(contains('Discussão Verdadeiro')));
      expect(body, isNot(contains('Bate-papo Verdadeira')));
      expect(body, isNot(contains('Heterossexual')));
      expect(body, isNot(contains('{showName}')));
      expect(body.split('&r').length - 1, 3);

      final match = RegExp(
        r'durante o programa de rádio sindicado "([^"]+)"',
      ).firstMatch(body);
      expect(match, isNotNull, reason: body);
      seenTitles.add(match!.group(1)!);
    }

    expect(seenTitles, equals(expectedTitles));
  });

  test('en_US AM IMPLOSION article preserves English show titles', () async {
    await LcsI18n.setLocale('en_US');

    final body = _amRadioArticle(1).storyText!;
    expect(body, contains('during the syndicated radio program "'));
    expect(
      body,
      matches(
        RegExp(
          r'during the syndicated radio program "'
          r'(Straight|Real|True) (Talk|Chat|Discussion)"',
        ),
      ),
    );
    expect(body, isNot(contains('programa de rádio')));
  });
}
