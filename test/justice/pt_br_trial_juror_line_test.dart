import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState();
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  Future<void> press(String key) async {
    console.injectKey(key);
    await pumpEventQueue();
  }

  Future<({Future<void> trialFuture})> runToJurorMakeup(String locale) async {
    await LcsI18n.initialize(locale);
    for (final key in gameState.politics.publicOpinion.keys.toList()) {
      gameState.politics.publicOpinion[key] = 100;
    }
    // Warm the unique attorney and defendant before seeding so jury selection
    // consumes the deterministic RNG sequence (roll 9 -> liberal jury, roll 3
    // -> juror line).
    uniqueCreatures.aceLiberalAttorney;
    final defendant = Creature()
      ..name = 'Alex Roe'
      ..wantedForCrimes[Crime.loitering] = 1;
    reseedRNG(seed: 6);
    final trialFuture = trial(defendant);
    await pumpEventQueue();

    await press('Enter');
    await press('Enter');
    await press('a');
    await press('Enter');
    return (trialFuture: trialFuture);
  }

  test(
    'pt_BR juror line wraps completely at 80 columns without breaking flow',
    () async {
      final (:trialFuture) = await runToJurorMakeup('pt_BR');
      const expected =
          'Um dos jurados mostra um SINAL SECRETO LIBERAL com a mão quando '
          'ninguém está olhando.';

      final jurorLines = [_consoleLine(5).trim(), _consoleLine(6).trim()];
      expect(jurorLines.where((line) => line.isNotEmpty).length, 2);
      expect(jurorLines.join(' '), equals(expected));
      expect(jurorLines.first, isNot(endsWith('ol')));
      for (final line in jurorLines) {
        expect(line.length, lessThanOrEqualTo(console.width));
      }
      expect(_consoleLine(7), isEmpty);

      await press('Enter');
      expect(_consoleLine(7), isNotEmpty);
      expect(_consoleLine(6).trim(), endsWith('olhando.'));
      expect(
        [_consoleLine(5), _consoleLine(6)].map((line) => line.trim()).join(' '),
        equals(expected),
      );

      await press('Enter');
      expect(_consoleLine(9), isNotEmpty);
      expect(_consoleLine(7), isNotEmpty);

      for (var i = 0; i < 40; i++) {
        await press('Enter');
      }
      await trialFuture;
    },
  );

  test('en_US juror line remains on a single row', () async {
    final (:trialFuture) = await runToJurorMakeup('en_US');
    const expected =
        'One of the jurors flashes a SECRET LIBERAL HAND SIGNAL when no one '
        'is looking.';

    expect(_consoleLine(5).trim(), equals(expected));
    expect(_consoleLine(6), isEmpty);
    expect(_consoleLine(5).length, lessThanOrEqualTo(console.width));

    await press('Enter');
    expect(_consoleLine(7), isNotEmpty);

    for (var i = 0; i < 40; i++) {
      await press('Enter');
    }
    await trialFuture;
  });
}
