import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/talk/drop_a_pickup_line.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String _text(List<String> rows) =>
    rows.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();

int _seedFor(int choice, int bound) {
  for (var seed = 1; seed < 10000; seed++) {
    reseedRNG(seed: seed);
    if (lcsRandom(bound) == choice) return seed;
  }
  throw StateError('Could not select pickup line $choice');
}

Future<List<List<String>>> _runPickup({
  required String locale,
  required int line,
  String speakerName = 'Luna Chilton',
  String targetName = 'Alex',
  bool noProfanity = false,
}) async {
  gameState = GameState();
  laws[Law.freeSpeech] = noProfanity
      ? DeepAlignment.archConservative
      : DeepAlignment.liberal;
  await LcsI18n.initialize(locale);
  final speaker = Creature.fromId(CreatureTypeIds.swat)
    ..name = speakerName
    ..rawSkill[Skill.seduction] = -100;
  final target = Creature.fromId(CreatureTypeIds.swat)
    ..name = targetName
    ..align = Alignment.liberal;
  gameState.lcs.pool.add(target);
  reseedRNG(seed: _seedFor(line, noProfanity ? 3 : 47));
  erase();
  final frames = <List<String>>[];
  console.flush = () => frames.add([
    for (final row in console.buffer)
      row.map((character) => character.glyph).join().trimRight(),
  ]);
  console
    ..injectKey('Enter')
    ..injectKey('Enter');
  await doYouComeHereOften(speaker, target);
  return frames;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);
  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    console.flush = () {};
    LcsI18n.reset();
    erase();
  });

  test('Portuguese train pickup line wraps before the response', () async {
    final frames = await _runPickup(locale: 'pt_BR', line: 12);
    const line =
        '"Vamos brincar de trem... você pode sentar na minha cara e eu vou fazer tchu-tchu-tchu."';
    expect(_text(frames.first), contains(line));
    final complete = frames.last;
    final endingRow = complete.indexWhere(
      (row) => row.contains('tchu-tchu-tchu."'),
    );
    final responseRow = complete.indexWhere((row) => row.contains('responde'));
    expect(endingRow, greaterThanOrEqualTo(0));
    expect(responseRow, greaterThan(endingRow));
  });

  test('English train pickup line remains intact', () async {
    final frames = await _runPickup(locale: 'en_US', line: 12);
    expect(
      _text(frames.first),
      contains(
        '"Let\'s play trains... you can sit on my face and I will chew chew chew."',
      ),
    );
  });

  test('speaker name and manually split pickup line both remain intact', () async {
    const name =
        'Ana Maria de Oliveira e Silva dos Santos de Almeida Pereira de Sousa Figueiredo';
    final frames = await _runPickup(
      locale: 'pt_BR',
      line: 4,
      speakerName: name,
    );
    expect(_text(frames.first), contains('$name diz,'));
    expect(
      _text(frames.first),
      contains(
        '"Sei que já te vi na caixa de leite de desaparecido, Porque você sumiu da minha vida."',
      ),
    );
    final endingRow = frames.last.indexWhere(
      (row) => row.contains('Porque você sumiu da minha vida."'),
    );
    final responseRow = frames.last.indexWhere(
      (row) => row.contains('responde'),
    );
    expect(responseRow, greaterThan(endingRow));
  });

  test('a long target name wraps without overwriting the response', () async {
    const name =
        'Ana Maria de Oliveira e Silva dos Santos de Almeida Pereira de Sousa Figueiredo';
    final frames = await _runPickup(
      locale: 'pt_BR',
      line: 12,
      targetName: name,
    );
    final finalText = _text(frames.last);
    expect(finalText, contains('$name responde'));
    expect(
      finalText.indexOf('tchu-tchu-tchu."'),
      lessThan(finalText.indexOf(name)),
    );
  });

  test('every opening line remains complete in both locales', () async {
    for (final locale in ['pt_BR', 'en_US']) {
      for (var line = 0; line < 47; line++) {
        final frames = await _runPickup(locale: locale, line: line);
        final opening = _text(frames.first.skip(10).toList());
        expect(opening, startsWith('"'), reason: '$locale line $line');
        expect(opening, endsWith('"'), reason: '$locale line $line');
      }
    }
  });

  test('censored opening lines remain complete in both locales', () async {
    for (final locale in ['pt_BR', 'en_US']) {
      for (var line = 0; line < 3; line++) {
        final frames = await _runPickup(
          locale: locale,
          line: line,
          noProfanity: true,
        );
        final opening = _text(frames.first.skip(10).toList());
        expect(opening, startsWith('"'), reason: '$locale line $line');
        expect(opening, endsWith('"'), reason: '$locale line $line');
      }
    }
  });
}
