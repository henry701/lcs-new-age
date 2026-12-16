import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/i18n/i18n.dart';

import '../test_support.dart';

List<String> _panicReactionKeys() {
  final source = File('lib/sitemode/fight.dart').readAsStringSync();
  final switchStart = source.indexOf(
    'final reaction = switch (lcsRandom(54)) {',
  );
  expect(switchStart, greaterThanOrEqualTo(0));
  final displayStart = source.indexOf('mvaddstrc(', switchStart);
  expect(displayStart, greaterThan(switchStart));

  final block = source.substring(switchStart, displayStart);
  final keys = RegExp(r'LcsI18n\.tr\("((?:[^"\\]|\\.)*)"\)')
      .allMatches(block)
      .map((match) => jsonDecode('"${match.group(1)}"') as String)
      .toSet();
  expect(
    keys,
    containsAll([
      'begins hyperventilating.',
      'pleads for mercy.',
      'prays softly...',
    ]),
  );
  return keys.toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  tearDown(LcsI18n.reset);

  test(
    'pt_BR panic reactions compose with a female name without forced article',
    () async {
      await LcsI18n.initialize('pt_BR');
      final reactionKeys = _panicReactionKeys();

      expect(
        LcsI18n.processString('The {name} {reaction}', {
          'name': 'Esther Read',
          'reaction': LcsI18n.tr('begins hyperventilating.'),
        }),
        'Esther Read começa a hiperventilar.',
      );
      expect(
        LcsI18n.processString('The {name} {reaction}', {
          'name': 'Esther Read',
          'reaction': LcsI18n.tr('pleads for mercy.'),
        }),
        'Esther Read implora por piedade.',
      );
      expect(
        LcsI18n.processString('The {name} {reaction}', {
          'name': 'Esther Read',
          'reaction': LcsI18n.tr('prays softly...'),
        }),
        'Esther Read reza baixinho...',
      );

      for (final key in reactionKeys) {
        final reaction = LcsI18n.tr(key);
        expect(reaction, isNot(key), reason: 'untranslated panic reaction');
        expect(
          reaction,
          matches(RegExp(r'^[^A-ZÁÀÂÃÉÊÍÓÔÕÚÇ]')),
          reason: 'panic reaction should start lowercase: $key => $reaction',
        );
        expect(reaction.trim(), reaction, reason: key);

        final rendered = LcsI18n.processString('The {name} {reaction}', {
          'name': 'Esther Read',
          'reaction': reaction,
        });
        expect(rendered, 'Esther Read $reaction', reason: key);
        expect(rendered, isNot(contains('O Esther')), reason: key);
        expect(rendered, isNot(contains('A Esther')), reason: key);
        expect(
          rendered,
          isNot(matches(RegExp(r'^(O|A|Um|Uma)\s'))),
          reason: key,
        );
      }
    },
  );

  test('English panic reactions retain the article before the name', () async {
    await LcsI18n.initialize('en_US');
    final reactionKeys = _panicReactionKeys();

    expect(
      LcsI18n.processString('The {name} {reaction}', {
        'name': 'Esther Read',
        'reaction': LcsI18n.tr('begins hyperventilating.'),
      }),
      'The Esther Read begins hyperventilating.',
    );

    for (final key in reactionKeys) {
      final reaction = LcsI18n.tr(key);
      expect(
        LcsI18n.processString('The {name} {reaction}', {
          'name': 'Esther Read',
          'reaction': reaction,
        }),
        'The Esther Read $reaction',
        reason: key,
      );
    }
  });
}
