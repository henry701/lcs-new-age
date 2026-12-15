import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await LcsI18n.initialize('pt_BR');
  });

  tearDown(LcsI18n.reset);

  test('AM radio titles use the noun form of show in Portuguese', () {
    expect(localizedAmRadioShowName('Morning', 'Show'), 'Programa Matinal');
    expect(localizedAmRadioShowName('Talk', 'Show'), 'Programa de Conversa');
    expect(localizedAmRadioShowName('Radio', 'Show'), 'Programa de Rádio');
  });

  test('AM radio title localization preserves the English title', () async {
    await LcsI18n.setLocale('en_US');

    expect(localizedAmRadioShowName('Morning', 'Show'), 'Morning Show');
  });
}
