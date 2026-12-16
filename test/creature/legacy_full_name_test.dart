import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/i18n/i18n.dart';

void main() {
  test('loaded justice name repairs two legacy UTF-8 decoding errors', () {
    final name = FullName.fromJson({
      'first': 'Ren\u00c3\u0083\u00c2\u00a9e',
      'middle': 'Aiko',
      'last': 'Gelbart',
      'gender': 'female',
    });

    expect(name.first, 'Renée');
    expect(name.middle, 'Aiko');
    expect(name.last, 'Gelbart');
    expect(name.toJson()['first'], 'Renée');
  });

  test('loaded full names preserve valid characters and other fields', () {
    final name = FullName.fromJson({
      'first': 'Renée',
      'middle': 'Maëlys',
      'last': 'François',
      'gender': 'female',
    });

    expect(name.toJson(), {
      'first': 'Renée',
      'middle': 'Maëlys',
      'last': 'François',
      'gender': 'female',
    });
    expect(repairLegacyMojibake('PÂNICO'), 'PÂNICO');
    expect(repairLegacyMojibake('RenÃx'), 'RenÃx');
  });
}
