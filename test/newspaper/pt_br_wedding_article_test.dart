import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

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

MajorEventContent _weddingContent(int seed) {
  final story = NewsStory.unpublished(NewsStories.majorEvent)
    ..publication = Publication.herald;
  reseedRNG(seed: seed);
  return generateMajorEventContent(View.lgbtRights, false, story);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    gameState = GameState();
    LcsI18n.reset();
    await LcsI18n.initialize('pt_BR');
  });
  tearDown(LcsI18n.reset);

  test('pt_BR wedding article agrees articles and possessive for a woman', () {
    final content = _weddingContent(25);
    final body = content.storyText!;

    expect(content.headline, 'WHAT THE LOVE');
    expect(
      body,
      contains(
        'Detroit, MI - Um local para casamentos realizou um suposto '
        '"casamento" entre uma mulher e o peixinho dourado dela.  '
        'A mulher, Antonella Stevenson, chegou ao altar acompanhada de '
        'sua guia espiritual, Angelina Douglas.&r',
      ),
    );
    expect(body, isNot(contains('entre mulher')));
    expect(
      body,
      isNot(
        contains(
          'mulher, Antonella Stevenson, chegou ao altar com a orientação de ela',
        ),
      ),
    );
    expect(body, isNot(contains('de ela')));
    expect(body, isNot(contains('de dele')));
    expect(body, isNot(contains('de elu')));
    expect(body, isNot(contains('entre  ')));
    expect(body, isNot(contains('de  ')));
    expect(body, isNot(contains('{')));
    expect(body, isNot(contains('was escorted')));
    expect(body.split('&r').length - 1, 4);
  });

  test('pt_BR wedding article agrees articles and possessive for a man', () {
    final body = _weddingContent(4).storyText!;

    expect(
      body,
      contains(
        'Evansville, IN - Um local para casamentos realizou um suposto '
        '"casamento" entre um homem e a waifu de anime dele.  '
        'O homem, Abraham Chao, chegou ao altar acompanhado de '
        'seu guia espiritual, Alyssa Richter.&r',
      ),
    );
    expect(body, isNot(contains('entre homem')));
    expect(body, isNot(contains('de ele')));
    expect(body, isNot(contains('de ela')));
    expect(body, isNot(contains('de dele')));
    expect(body, isNot(contains('entre  ')));
    expect(body, isNot(contains('de  ')));
    expect(body, isNot(contains('{')));
    expect(body.split('&r').length - 1, 4);
  });

  test('pt_BR wedding article handles a nonbinary partner', () {
    final english = _loadLocaleCatalog('en_US');
    final template = english.keys.firstWhere(
      (key) =>
          key.startsWith('{city} - A local wedding venue') &&
          !key.endsWith('(male)') &&
          !key.endsWith('(female)') &&
          !key.endsWith('(nonbinary)'),
    );
    final rendered = LcsI18n.processStringGendered(template, {
      'city': 'Springfield, IL',
      'person': LcsI18n.tr(Gender.nonbinary.manWoman),
      'partner': 'uma caçarola de atum-albacora',
      'primaryPartner': 'Alex Doe',
      'pronoun': LcsI18n.translatePronoun(
        Gender.nonbinary.hisHer,
        role: PronounRole.determiner,
      ),
      'spiritualGuide': 'Robin Roe',
      'firstPersonPartner': 'meu amor',
      'activist': 'Sam Poe',
      'spiritualGuideLast': 'Roe',
      'activistLast': 'Poe',
      'primaryPartnerLast': 'Doe',
    }, gender: Gender.nonbinary);

    expect(
      rendered,
      startsWith(
        'Springfield, IL - Um local para casamentos realizou um suposto '
        '"casamento" entre uma pessoa amiga e uma caçarola de atum-albacora.  '
        'A pessoa amiga, Alex Doe, chegou ao altar acompanhade de '
        'sue guia espiritual, Robin Roe.&r',
      ),
    );
    expect(rendered, isNot(contains('de ela')));
    expect(rendered, isNot(contains('de dele')));
    expect(rendered, isNot(contains('de elu')));
    expect(rendered, isNot(contains(' entre  ')));
    expect(rendered, isNot(contains(' de  ')));
    expect(rendered.split('&r').length - 1, 4);
  });

  test('English wedding article retains the original source wording', () async {
    await LcsI18n.setLocale('en_US');
    final body = _weddingContent(25).storyText!;

    expect(
      body,
      startsWith(
        'Detroit, MI - A local wedding venue has conducted a so-called '
        '"wedding" between a woman and her goldfish.  '
        'The woman, Antonella Stevenson, was escorted down the aisle by '
        'her spiritual guru, Angelina Douglas.&r',
      ),
    );
    expect(body, isNot(contains('entre uma mulher')));
    expect(body.split('&r').length - 1, 4);
  });

  test('possessive determiners translate by gender role', () async {
    expect(
      LcsI18n.translatePronoun('her', role: PronounRole.determiner),
      'sua',
    );
    expect(
      LcsI18n.translatePronoun('his', role: PronounRole.determiner),
      'seu',
    );
    expect(
      LcsI18n.translatePronoun('their', role: PronounRole.determiner),
      'sue',
    );
    await LcsI18n.setLocale('en_US');
    expect(
      LcsI18n.translatePronoun('her', role: PronounRole.determiner),
      'her',
    );
  });
}
