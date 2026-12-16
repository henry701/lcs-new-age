import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/justice/prison.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trim();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState();
    LcsI18n.reset();
    console.injectedKeys.clear();
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    LcsI18n.reset();
    erase();
  });

  Future<List<String>> renderScene({
    required String locale,
    required int seed,
    required int heart,
  }) async {
    await LcsI18n.initialize(locale);
    final prisoner = Creature()
      ..name = 'Dylan Bump'
      ..juice = 100
      ..rawAttributes[Attribute.heart] = heart;
    reseedRNG(seed: seed);
    console.injectKey('Enter');

    final scene = prisonScene(prisoner);
    await pumpEventQueue();
    final lines = [_consoleLine(8), _consoleLine(9)];
    console.injectKey('Enter');
    await scene;
    return lines;
  }

  for (final scenario in [
    (
      'pt_BR',
      1,
      100,
      'Dylan Bump inventa novas canções de protesto enquanto está na prisão. '
          '(+20 juice)',
    ),
    (
      'pt_BR',
      4,
      1,
      'Dylan Bump se envolve em uma briga e é punido com serviço de latrina. '
          '(-20 juice)',
    ),
    (
      'en_US',
      1,
      100,
      'Dylan Bump thinks up new protest songs while in prison. (+20 juice)',
    ),
    (
      'en_US',
      4,
      1,
      'Dylan Bump gets into a fight and is punished with latrine duty. '
          '(-20 juice)',
    ),
  ]) {
    test(
      'prison scene ${scenario.$1} seed ${scenario.$2} shows complete suffix',
      () async {
        final lines = await renderScene(
          locale: scenario.$1,
          seed: scenario.$2,
          heart: scenario.$3,
        );
        final rendered = lines.where((line) => line.isNotEmpty).join(' ');

        expect(rendered, equals(scenario.$4));
        expect(rendered, matches(RegExp(r'\([+-]20 juice\)$')));
        for (final line in lines) {
          expect(line.length, lessThanOrEqualTo(console.width));
        }
      },
    );
  }

  test('prison scene wrapper calls avoid raw Dart interpolation', () {
    final source = File('lib/justice/prison.dart').readAsStringSync();
    final start = source.indexOf('Future<void> _prisonSceneLine(');
    final end = source.indexOf('Future<void> prison(', start);
    expect(start, isNot(-1));
    expect(end, greaterThan(start));

    final sceneLine = source.substring(start, end);
    expect(sceneLine, isNot(contains(r'$')));
  });
}
