import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

const _solutionTranslations = <String, String>{
  'to build a border wall': 'construir um muro na fronteira',
  'to increase border patrols': 'aumentar as patrulhas de fronteira',
  'to deport everyone who isn\'t white': 'deportar todos que não são brancos',
  'to end birthright citizenship': 'acabar com a cidadania por nascimento',
  'to crack down on sanctuary cities': 'reprimir cidades santuário',
  'stricter immigration laws': 'aprovar leis de imigração mais rígidas',
};

const _impactTranslations = <String, String>{
  'draining local resources': 'drenando recursos locais',
  'taking jobs from American citizens':
      'tirando empregos de cidadãos americanos',
  'increasing crime rates': 'aumentando as taxas de criminalidade',
  'overwhelming social services': 'sobrecarregando serviços sociais',
  'lowering wages': 'reduzindo salários',
  'increasing housing costs': 'aumentando os custos de habitação',
  'straining public schools': 'sobrecarregando escolas públicas',
};

Map<String, String> _loadLocaleCatalog(String locale) {
  final entries = <String, String>{};
  final pattern = RegExp('^app_${RegExp.escape(locale)}_part\\d+\\.arb\$');
  for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
    if (!pattern.hasMatch(file.path.split('/').last)) continue;
    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final entry in decoded.entries) {
      if (entry.key.startsWith('@') || entry.value is! String) continue;
      entries[entry.key] = entry.value as String;
    }
  }
  return entries;
}

Map<String, dynamic> _articleParams({
  required String solution,
  required String impact,
  required String immigrationStatus,
}) => {
  'city': 'Springfield, IL',
  'criminal': 'Alex Doe',
  'immigrationStatus': immigrationStatus,
  'heShe': 'ele',
  'crime': 'defecando na bandeira dos E.U.A.',
  'himHer': 'ele',
  'bastard': 'canalha',
  'solution': solution,
  'congressman': 'Deputado Shelby',
  'impact': impact,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final englishCatalog = _loadLocaleCatalog('en_US');
  final portugueseCatalog = _loadLocaleCatalog('pt_BR');
  final sourceTemplateKey = englishCatalog.keys.singleWhere(
    (key) => key.startsWith('{city} - The nationwide manhunt is over'),
  );

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
  });
  tearDown(LcsI18n.reset);

  test('pt_BR immigration options use consistent verb phrases', () {
    for (final entry in _solutionTranslations.entries) {
      expect(portugueseCatalog[entry.key], entry.value, reason: entry.key);
    }
    for (final entry in _impactTranslations.entries) {
      expect(portugueseCatalog[entry.key], entry.value, reason: entry.key);
    }

    final template = portugueseCatalog[sourceTemplateKey]!;
    expect(template, contains('precisamos {solution}'));
    expect(template, isNot(contains('precisamos de {solution}')));
    expect(template, contains('continuem {impact}'));
  });

  test(
    'pt_BR immigration article composes grammatically for all 42 combinations',
    () {
      final seen = <String>{};
      for (final solutionKey in _solutionTranslations.keys) {
        for (final impactKey in _impactTranslations.keys) {
          final solution = portugueseCatalog[solutionKey]!;
          final impact = portugueseCatalog[impactKey]!;
          final reason = '$solutionKey / $impactKey';
          final rendered = LcsI18n.processString(
            sourceTemplateKey,
            _articleParams(
              solution: solution,
              impact: impact,
              immigrationStatus: LcsI18n.tr('illegal immigrant'),
            ),
          );

          expect(
            rendered,
            contains('precisamos $solution", disse'),
            reason: reason,
          );
          expect(rendered, contains('continuem $impact.'), reason: reason);
          expect(rendered, isNot(contains('precisamos de ')), reason: reason);
          expect(rendered, isNot(contains('de para')), reason: reason);
          for (final forbidden in [
            'continuem aumento',
            'continuem redução',
            'continuem serviços',
            'continuem sobrecarregados',
          ]) {
            expect(rendered, isNot(contains(forbidden)), reason: reason);
          }
          expect(rendered, isNot(contains('{')), reason: reason);
          seen.add('$solutionKey/$impactKey');
        }
      }
      expect(seen, hasLength(42));
    },
  );

  test(
    'English immigration article remains grammatical for all combinations',
    () async {
      for (final key in [
        ..._solutionTranslations.keys,
        ..._impactTranslations.keys,
      ]) {
        expect(englishCatalog[key], key, reason: key);
      }

      await LcsI18n.setLocale('en_US');
      for (final solution in _solutionTranslations.keys) {
        for (final impact in _impactTranslations.keys) {
          final reason = '$solution / $impact';
          final rendered = LcsI18n.processString(
            sourceTemplateKey,
            _articleParams(
              solution: solution,
              impact: impact,
              immigrationStatus: LcsI18n.tr('illegal immigrant'),
            ),
          );

          expect(
            rendered,
            contains('we need $solution," said'),
            reason: reason,
          );
          expect(rendered, contains('from $impact.&r'), reason: reason);
          expect(rendered, isNot(contains('{')), reason: reason);
        }
      }
    },
  );

  test(
    'pt_BR generated immigration articles stay grammatical across seeds',
    () {
      final story = NewsStory.unpublished(NewsStories.majorEvent)
        ..publication = Publication.herald;
      final solutionPattern = RegExp(r' precisamos (.+?)", disse');
      final impactPattern = RegExp(r'continuem (.+?)\.&r');
      final observedSolutions = <String>{};
      final observedImpacts = <String>{};

      for (var seed = 1; seed <= 200; seed++) {
        reseedRNG(seed: seed);
        final body = generateMajorEventContent(
          View.immigration,
          false,
          story,
        ).storyText!;

        expect(body, isNot(contains('precisamos de ')), reason: 'seed $seed');
        expect(body, isNot(contains('de para')), reason: 'seed $seed');
        for (final forbidden in [
          'continuem aumento',
          'continuem redução',
          'continuem serviços',
          'continuem sobrecarregados',
        ]) {
          expect(body, isNot(contains(forbidden)), reason: 'seed $seed');
        }
        expect(body, isNot(contains('{')), reason: 'seed $seed');

        final solutionMatch = solutionPattern.firstMatch(body);
        final impactMatch = impactPattern.firstMatch(body);
        expect(solutionMatch, isNotNull, reason: 'seed $seed: $body');
        expect(impactMatch, isNotNull, reason: 'seed $seed: $body');
        final solution = solutionMatch!.group(1)!;
        final impact = impactMatch!.group(1)!;
        expect(
          _solutionTranslations.values,
          contains(solution),
          reason: 'seed $seed: $body',
        );
        expect(
          _impactTranslations.values,
          contains(impact),
          reason: 'seed $seed: $body',
        );
        observedSolutions.add(solution);
        observedImpacts.add(impact);
      }

      expect(observedSolutions, containsAll(_solutionTranslations.values));
      expect(observedImpacts, containsAll(_impactTranslations.values));
    },
  );
}
