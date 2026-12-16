import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/daily/activities/hacking.dart';
import 'package:lcs_new_age/i18n/i18n.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(LcsI18n.reset);

  test('paid-class activity description is localized in Portuguese', () {
    expect(
      LcsI18n.processString(
        'Quickly and safely gains experience for {price}/day.',
        {'price': LcsI18n.currencyAmount(30)},
      ),
      'Ganha experiência de forma rápida e segura por US\$ 30/dia.',
    );
  });

  test('minor hacking messages use complete Portuguese sentences', () {
    const actions = {
      'defaced': (
        'Ezekiel McFadden pichou o blog Conservador.',
        'Seus hackers picharam o blog Conservador.',
      ),
      'knocked out': (
        'Ezekiel McFadden tirou o blog Conservador do ar.',
        'Seus hackers tiraram o blog Conservador do ar.',
      ),
      'crashed': (
        'Ezekiel McFadden derrubou o blog Conservador.',
        'Seus hackers derrubaram o blog Conservador.',
      ),
      'hacked': (
        'Ezekiel McFadden invadiu o blog Conservador.',
        'Seus hackers invadiram o blog Conservador.',
      ),
    };

    for (final entry in actions.entries) {
      expect(
        formatMinorHackMessage(
          name: 'Ezekiel McFadden',
          action: entry.key,
          target: 'Conservative blog',
          team: false,
        ),
        entry.value.$1,
      );
      expect(
        formatMinorHackMessage(
          name: 'Ezekiel McFadden',
          action: entry.key,
          target: 'Conservative blog',
          team: true,
        ),
        entry.value.$2,
      );
    }
  });
}
