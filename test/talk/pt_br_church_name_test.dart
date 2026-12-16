import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/talk/drop_a_pickup_line.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

const _firstWords = ["Holy", "Sacred", "Abiding", "Faithful", "Eternal"];
const _secondWords = ["Cross", "Hope", "Flame", "Family", "Refuge"];
const _thirdWords = ["Church", "Cathedral", "Temple", "Chapel"];

const _thirdPtBr = {
  "Church": "Igreja",
  "Cathedral": "Catedral",
  "Temple": "Templo",
  "Chapel": "Capela",
};

const _secondPtBr = {
  "Cross": "Cruz",
  "Hope": "Esperança",
  "Flame": "Chama",
  "Family": "Família",
  "Refuge": "Refúgio",
};

const _feminineFirstPtBr = {
  "Holy": "Sagrada",
  "Sacred": "Sagrada",
  "Abiding": "Perpétua",
  "Faithful": "Fiel",
  "Eternal": "Eterna",
};

const _masculineFirstPtBr = {
  "Holy": "Sagrado",
  "Sacred": "Sagrado",
  "Abiding": "Perpétuo",
  "Faithful": "Fiel",
  "Eternal": "Eterno",
};

const _masculineSeconds = {"Refuge"};

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

int _seedFor(int choice, int bound) {
  for (var seed = 1; seed < 10000; seed++) {
    reseedRNG(seed: seed);
    if (lcsRandom(bound) == choice) return seed;
  }
  throw StateError('Could not select seed for choice $choice');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    LcsI18n.reset();
    erase();
  });

  tearDown(() {
    LcsI18n.reset();
    console.injectedKeys.clear();
    console.lastKey = null;
    console.flush = () {};
    erase();
  });

  test(
    'all 100 pt_BR church names use Portuguese order and gender agreement',
    () async {
      await LcsI18n.initialize('pt_BR');
      final rendered = <String>[];

      for (final first in _firstWords) {
        for (final second in _secondWords) {
          final masculine = _masculineSeconds.contains(second);
          final article = masculine ? "do" : "da";
          final adjective = (masculine
              ? _masculineFirstPtBr
              : _feminineFirstPtBr)[first]!;
          for (final third in _thirdWords) {
            final name = composeChurchName(first, second, third);
            rendered.add(name);
            expect(
              name,
              equals(
                "${_thirdPtBr[third]} $article $adjective ${_secondPtBr[second]}",
              ),
              reason: '$first $second $third',
            );
            expect(name, startsWith(_thirdPtBr[third]!));
            expect(name, isNot(contains("{")));
            expect(name, isNot(contains("}")));
            for (final english in [
              ..._firstWords,
              ..._secondWords,
              ..._thirdWords,
            ]) {
              expect(name, isNot(contains(english)));
            }
          }
        }
      }

      expect(rendered, hasLength(100));
      expect(rendered, isNot(contains("Sagrado Esperança Igreja")));
      expect(rendered, contains("Igreja da Sagrada Esperança"));
      expect(rendered, contains("Igreja do Sagrado Refúgio"));
      expect(rendered, contains("Catedral da Sagrada Cruz"));
      expect(rendered, contains("Templo da Sagrada Chama"));
      expect(rendered, contains("Capela da Sagrada Família"));
      expect(rendered, contains("Templo do Eterno Refúgio"));
      expect(rendered, contains("Igreja da Sagrada Família"));
      expect(LcsI18n.getMissingTranslations(), isEmpty);
    },
  );

  test(
    'all 100 en_US church names keep the original English word order',
    () async {
      await LcsI18n.initialize('en_US');

      for (final first in _firstWords) {
        for (final second in _secondWords) {
          for (final third in _thirdWords) {
            expect(
              composeChurchName(first, second, third),
              equals("$first $second $third"),
              reason: '$first $second $third',
            );
          }
        }
      }
    },
  );

  test(
    'longest pt_BR church name fits Supreme Court and pickup dialogue rows',
    () async {
      await LcsI18n.initialize('pt_BR');
      final names = [
        for (final first in _firstWords)
          for (final second in _secondWords)
            for (final third in _thirdWords)
              composeChurchName(first, second, third),
      ];
      final longest = names.reduce((a, b) => strLenX(a) >= strLenX(b) ? a : b);
      expect(longest, equals("Catedral da Perpétua Esperança"));

      move(0, 0);
      addstr(
        "{name1} {versus} {name2}",
        params: {"name1": "Chu", "versus": "v.", "name2": longest},
      );
      final caseName = "Chu v. $longest";
      expect(_consoleLine(0), equals(caseName));
      expect(strLenX(_consoleLine(0)), lessThan(CONSOLE_WIDTH));
      expect(_consoleLine(1), isEmpty);

      move(2, 0);
      addstr('"{churchName}. Why?"', params: {"churchName": longest});
      final pickupLine = '"$longest. Por quê?"';
      expect(_consoleLine(2), equals(pickupLine));
      expect(strLenX(_consoleLine(2)), lessThan(CONSOLE_WIDTH));
      expect(_consoleLine(3), isEmpty);
      expect(pickupLine, isNot(contains("…")));
      expect(LcsI18n.getMissingTranslations(), isEmpty);
    },
  );

  test(
    'censored pickup dialogue renders a composed pt_BR church name',
    () async {
      gameState = GameState();
      laws[Law.freeSpeech] = DeepAlignment.archConservative;
      await LcsI18n.initialize('pt_BR');
      final speaker = Creature.fromId(CreatureTypeIds.swat)
        ..name = 'Luna Chilton'
        ..rawSkill[Skill.seduction] = -100;
      final target = Creature.fromId(CreatureTypeIds.swat)
        ..name = 'Alex'
        ..align = Alignment.conservative;
      gameState.lcs.pool.add(target);
      reseedRNG(seed: _seedFor(0, 3));
      final frames = <List<String>>[];
      console.flush = () => frames.add([
        for (var row = 0; row < console.height; row++)
          row < console.buffer.length
              ? console.buffer[row].map((character) => character.glyph).join()
              : '',
      ]);
      console
        ..injectKey('Enter')
        ..injectKey('Enter');
      await doYouComeHereOften(speaker, target);

      final finalText = frames.last.join(' ');
      expect(
        RegExp(
          r'"(?:Igreja|Catedral|Templo|Capela) (?:da|do) [^".]+. Por quê\?"',
        ).hasMatch(finalText),
        isTrue,
        reason: finalText,
      );
      expect(finalText, isNot(contains('Sagrado Esperança Igreja')));
      expect(finalText, isNot(contains('Igreja Igreja')));
    },
  );
}
