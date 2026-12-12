import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/activities/trouble.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState();
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    erase();
  });

  // Each seed selects the given issue with two points of influence.
  for (final (issue, seed, en, pt) in const [
    (
      View.retirement,
      26,
      'Cecil marched for a dignified retirement!',
      'Cecil marchou por uma aposentadoria digna!',
    ),
    (
      View.housing,
      94,
      'Cecil rallied for affordable housing!',
      'Cecil se manifestou por moradia acessível!',
    ),
    (
      View.healthcare,
      178,
      'Cecil marched for universal healthcare!',
      'Cecil marchou pelo acesso universal à saúde!',
    ),
  ]) {
    for (final (locale, message) in [('en_US', en), ('pt_BR', pt)]) {
      test('Liberal Disobedience reports ${issue.name} in $locale', () async {
        await LcsI18n.initialize(locale);
        final activist = Creature()..name = 'Cecil';
        console.injectKey('Enter');
        reseedRNG(seed: seed);

        await doActivityTrouble([activist]);

        expect(politics.backgroundInfluence[issue], 2);
        expect(activist.juice, 1);
        expect(console.buffer[8].map((c) => c.glyph).join(), contains(message));
      });
    }
  }

  test(
    'retirement protest keeps group wording and censored speech bonus',
    () async {
      await LcsI18n.initialize('pt_BR');
      laws[Law.freeSpeech] = DeepAlignment.archConservative;
      final activists = [Creature(), Creature()];
      console.injectKey('Enter');
      reseedRNG(seed: 72);

      await doActivityTrouble(activists);

      expect(politics.backgroundInfluence[View.retirement], 2);
      expect(activists.map((c) => c.juice), everyElement(2));
      expect(
        console.buffer[8].map((c) => c.glyph).join(),
        contains('O grupo de ativistas marchou por uma aposentadoria digna!'),
      );
    },
  );
}
