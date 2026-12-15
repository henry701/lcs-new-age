import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/activities/teaching.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trimRight();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  late Site safehouse;

  setUp(() {
    gameState = GameState();
    makeWorld();
    safehouse = sites.firstWhere((site) => site.type == SiteType.warehouse);
    console.injectedKeys.clear();
    console.lastKey = null;
    erase();
    move(0, 0);
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  const scenarios = [
    (
      ActivityType.teachLiberalArts,
      'pt_BR',
      'Esther Read não tem alunos e vai parar de ensinar Artes Liberais.',
    ),
    (
      ActivityType.teachLiberalArts,
      'en_US',
      'Esther Read has no students and will stop Teaching Liberal Arts.',
    ),
    (
      ActivityType.teachFighting,
      'pt_BR',
      'Esther Read não tem alunos e vai parar de ensinar Combate.',
    ),
    (
      ActivityType.teachFighting,
      'en_US',
      'Esther Read has no students and will stop Teaching Fighting.',
    ),
    (
      ActivityType.teachCovert,
      'pt_BR',
      'Esther Read não tem alunos e vai parar de ensinar Operações Secretas.',
    ),
    (
      ActivityType.teachCovert,
      'en_US',
      'Esther Read has no students and will stop Teaching Covert Ops.',
    ),
  ];

  for (final locale in ['pt_BR', 'en_US']) {
    test(
      '$locale stop-teaching messages use complete grammatical templates',
      () async {
        await LcsI18n.initialize(locale);

        for (final (type, scenarioLocale, expected) in scenarios) {
          if (scenarioLocale != locale) continue;
          erase();
          console.injectedKeys.clear();
          final teacher = Creature()
            ..name = 'Esther Read'
            ..align = Alignment.liberal
            ..location = safehouse
            ..activity = Activity(type);
          pool.add(teacher);
          console.injectKey('Enter');

          await doActivityTeach([teacher]);

          final line = _consoleLine(8);
          final messageCell = console.buffer[8]
              .sublist(1, 1 + expected.length)
              .map((character) => character.glyph)
              .join();
          expect(messageCell, equals(expected));
          expect(line, isNot(contains('Ensinando')));
          expect(line, isNot(contains('{name}')));
          expect(line, isNot(contains('{activity}')));
          expect(line, isNot(contains(r'$')));
          expect(teacher.activity.type, ActivityType.none);
          pool.remove(teacher);
        }

        expect(LcsI18n.getMissingTranslations(), isEmpty);
      },
    );
  }

  test('teaching stop-message wrapper calls avoid raw Dart interpolation', () {
    final source = File(
      'lib/daily/activities/teaching.dart',
    ).readAsStringSync();
    expect(source, isNot(contains(r'$')));
    expect(source, isNot(contains('{activity}')));
    expect(source, contains('params: {"name": teacher.name}'));
  });
}
