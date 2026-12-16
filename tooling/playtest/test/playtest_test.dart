import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/politics/views.dart';

import '../src/playtest_screen.dart';

void main() {
  const menu = '  Escolha   \nA - Nome\nB - Outra\nC - Caixa\nD - Sair\n     ';
  test('compact view preserves indent and internal gaps, full is lossless', () {
    const map = '  @  #  \n        \n   >    \n        ';
    expect(renderScreen(map), '  @  #\n\n   >');
    expect(renderScreen(map, mode: Display.full), map);
    expect(screenId('a', map), isNot(screenId('b', map)));
    expect(screenId('a', map), isNot(screenId('a', map.trim())));
  });

  test('menu mode labels partial results and falls back on missing keys', () {
    const options =
        'Options\n  I - Interface    C - Conteúdo\n  Help\n  B - Voltar';
    expect(
      renderScreen(options, mode: Display.menu),
      'Só atalhos\nI - Interface    C - Conteúdo\nB - Voltar',
    );
    expect(renderScreen('Notícia', mode: Display.menu), 'Notícia');
    expect(renderScreen(menu, previous: menu), '= mesma tela');
  });

  test('small changes include a deletion and absolute row numbers', () {
    final next = menu.replaceFirst('B - Outra', '');
    expect(renderScreen(next, previous: menu), 'Δ\n3|-');
    expect(renderScreen('Notícia', previous: menu), 'Notícia');
  });

  test('validates the entire plan and resolves only unique choices', () {
    final plan = Plan.parse({
      'steps': [
        {'before': 'Escolha', 'choice': '(?m)^([A-Z]) - Nome', 'after': 'Ok'},
      ],
    });
    expect(plan.steps.single.resolve(menu), 'A');
    expect(
      () => plan.steps.single.resolve('$menu\nB - Nome'),
      throwsFormatException,
    );
    expect(() => plan.steps.single.resolve('Nome'), throwsFormatException);
    for (final invalid in [
      {'key': 'Enter', 'after': '['},
      {'before': 'Outra', 'key': 'Enter', 'after': '['},
      {
        'before': 'Outra',
        'key': 'Enter',
        'after': 'Ok',
        'allowUnchanged': true,
      },
      {'before': 'Outra', 'key': 'a', 'after': 'Ok', 'choice': '(a)'},
      {'before': 'Outra', 'choice': '[A-Z] - Outra', 'after': 'Ok'},
      {'before': 'Outra', 'key': 'a', 'after': 'Ok', 'afetr': 'Outra'},
    ]) {
      expect(
        () => Plan.parse({
          'steps': [
            {'before': 'Escolha', 'key': 'A', 'after': 'Outra'},
            invalid,
          ],
        }),
        throwsFormatException,
      );
    }
    expect(() => Plan.inline(['a', 'Idioma', 'p']), throwsFormatException);
  });

  test('a batch stops at an alert even if the result matches', () async {
    final plan = Plan.parse({
      'stops': ['Alerta'],
      'steps': [
        {'before': 'Escolha', 'key': 'A', 'after': 'Base'},
        {'before': 'Base', 'key': 'b', 'after': 'Fim'},
      ],
    });
    final sent = <String>[];
    await expectLater(
      plan.play(menu, (expected, key) async {
        sent.add(key);
        return 'Alerta Base';
      }),
      throwsFormatException,
    );
    expect(sent, ['A']);
  });

  test(
    'short menu sequence confirms each transition and stops on mismatch',
    () async {
      final plan = Plan.inline(['a', 'Idioma', 'p', 'Opções']);
      final sent = <String>[];
      Future<String> act(String screen, String key) async {
        sent.add(key);
        return key == 'a' ? 'Idioma' : 'Opções';
      }

      expect(await plan.play(menu, act), 'Opções');
      expect(sent, ['a', 'p']);
      await expectLater(
        plan.play(menu, (_, key) async => key == 'a' ? 'Idioma' : 'Base'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'passo',
            contains('2/2'),
          ),
        ),
      );
      for (final unexpected in [menu, '', 'Seleção automática']) {
        sent.clear();
        await expectLater(
          plan.play(menu, (screen, key) async {
            sent.add(key);
            return unexpected;
          }),
          throwsFormatException,
        );
        expect(sent, ['a']);
      }
    },
  );

  group('offline brief', () {
    late Directory temp;
    setUp(() => temp = Directory.systemTemp.createTempSync('lcs-brief-'));
    tearDown(() => temp.deleteSync(recursive: true));

    File save(
      String name, {
      int id = 1,
      int mood = 75,
      bool partial = false,
      String played = '2026-12-04',
    }) {
      final file = File('${temp.path}/$name.json');
      file.writeAsStringSync(
        jsonEncode({
          'gameId': '$id',
          'lastPlayed': played,
          'version': '1.0',
          'saveData': {
            'uniqueGameId': id,
            'date': '2073-02-01',
            'ccsState': 'defeated',
            'politics': {
              'publicOpinion': {
                for (final issue in View.values.take(View.amRadio.index))
                  if (!partial || issue != View.military) issue.name: mood,
                'lcsLiked': 95,
                'amRadio': 1,
                'cableNews': 2,
                'lcsKnown': 0,
              },
              'laws': {'a': 'liberal', 'b': 'eliteLiberal'},
              'house': ['liberal', 'eliteLiberal', 'moderate', 'liberal'],
              'senate': ['moderate'],
              'court': ['eliteLiberal'],
              'exec': {'president': 'eliteLiberal', 'vicePresident': 'liberal'},
            },
            'ledger': {'_funds': 205},
            'lcs': {
              'pool': [
                {
                  'alive': true,
                  'align': 'liberal',
                  'missing': false,
                  'sleeperAgent': false,
                  'id': 10,
                  'hireId': 15,
                  'activity': {'type': 'study', 'skill': 'persuasion'},
                  'juice': 90,
                  'wantedForCrimes': {'theft': 1},
                  'name': 'Faye',
                  'heat': 12,
                  'locationId': 'Site47',
                },
                {
                  'alive': true,
                  'align': 'liberal',
                  'missing': false,
                  'sleeperAgent': true,
                  'name': 'Zeke',
                  'id': 15,
                  'activity': {'type': 'sleeperRecruit'},
                  'juice': 300,
                },
                {'alive': false, 'align': 'liberal'},
              ],
            },
            'cities': [
              {
                'districts': [
                  {
                    'sites': [
                      {
                        'controller': 'lcs',
                        'id': 47,
                        'heat': 3,
                        'siege': {
                          'activeSiegeType': 'none',
                          'underAttack': false,
                          'timeuntilcorps': 0,
                          'timeUntilCops': -1,
                        },
                      },
                    ],
                  },
                ],
              },
            ],
          },
        }),
      );
      return file;
    }

    Future<ProcessResult> brief(File file, [File? old]) => Process.run('dart', [
      'tooling/playtest/playtest.dart',
      'brief',
      file.path,
      if (old != null) old.path,
    ]);

    test(
      'separates approval, mood and elite counts, flags zero-day timer',
      () async {
        final file = save('new');
        final raw = file.readAsBytesSync();
        final result = await brief(file, save('old', mood: 70));
        expect(result.exitCode, 0, reason: result.stderr as String);
        final output = result.stdout as String;
        for (final value in [
          r'US$205',
          '75.00%',
          '+5.00',
          '95.00%',
          'Câmara 1/3',
          'Executivo 1/2',
          'Faye',
          '47',
          'corps=0',
          'infiltrados 1',
        ]) {
          expect(output, contains(value));
        }
        expect(output, isNot(contains('Cops=-1')));
        expect(file.readAsBytesSync(), raw);
      },
    );

    test(
      'filters the roster by activity without dumping the rest of the team',
      () async {
        final result = await Process.run('dart', [
          'tooling/playtest/playtest.dart',
          'roster',
          save('team').path,
          'PERSUASION',
        ]);
        expect(result.exitCode, 0);
        final text = result.stdout as String;
        expect(text, contains('Faye'));
        expect(text, contains('Site47'));
        expect(text, contains('← Zeke'));
        expect(text, contains('procurado'));
        expect(text, isNot(contains('sleeperRecruit')));
      },
    );

    test('rejects mismatched campaigns and incomplete mood data', () async {
      for (final result in [
        await brief(save('new'), save('other', id: 2)),
        await brief(save('new'), save('later', played: '2026-12-05')),
        await brief(save('partial', partial: true)),
      ]) {
        expect(result.exitCode, isNot(0));
        expect(result.stdout, isEmpty);
        expect(result.stderr as String, isNot(contains('Unhandled exception')));
      }
    });
  });
}
