import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import '../test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() async {
    await LcsI18n.initialize('pt_BR');
  });
  tearDown(LcsI18n.reset);

  test('Portuguese stolen vehicle colors agree with feminine nouns', () {
    final pickup = Vehicle('PICKUP')
      ..color = 'Red'
      ..heat = 1;
    expect(pickup.fullName(), 'Veículo roubado: Picape Vermelha');
    expect(
      pickup.fullName(lowercaseFirst: true),
      'veículo roubado: Picape Vermelha',
    );

    final van = Vehicle('VAN')
      ..color = 'Black'
      ..heat = 1;
    expect(van.fullName(), 'Veículo roubado: Van Preta');

    final wagon = Vehicle('STATIONWAGON')
      ..color = 'White'
      ..heat = 1;
    expect(wagon.fullName(), 'Veículo roubado: Perua Branca');
    expect(wagon.fullName(extraVerbose: true), 'Veículo roubado: Perua Branca');
  });

  test('Portuguese stolen vehicle colors agree with masculine nouns', () {
    final sport = Vehicle('SPORTSCAR')
      ..color = 'Red'
      ..heat = 1;
    expect(sport.fullName(), 'Veículo roubado: Esportivo Vermelho');

    final bug = Vehicle('BUG')
      ..color = 'Black'
      ..heat = 1;
    expect(bug.fullName(), 'Veículo roubado: Fusca Preto');

    final jeep = Vehicle('JEEP')
      ..color = 'White'
      ..heat = 1;
    expect(jeep.fullName(), 'Veículo roubado: Jipe Branco');

    final suv = Vehicle('SUV')
      ..color = 'Green'
      ..heat = 1;
    expect(suv.fullName(), 'Veículo roubado: SUV Verde');
  });

  test(
    'Portuguese stolen vehicle colors agree for every vehicle and color',
    () {
      const feminineVehicleIds = {'PICKUP', 'STATIONWAGON', 'VAN'};
      const masculineColors = {
        'Red': 'Vermelho',
        'White': 'Branco',
        'Blue': 'Azul',
        'Beige': 'Bege',
        'Black': 'Preto',
        'Green': 'Verde',
        'Orange': 'Laranja',
        'Golden': 'Dourado',
      };
      const feminineColors = {
        'Red': 'Vermelha',
        'White': 'Branca',
        'Blue': 'Azul',
        'Beige': 'Bege',
        'Black': 'Preta',
        'Green': 'Verde',
        'Orange': 'Laranja',
        'Golden': 'Dourada',
      };

      final displayVehicles = vehicleTypes.values
          .where((type) => type.displayColor)
          .toList();
      expect(displayVehicles, isNotEmpty);

      for (final type in displayVehicles) {
        final feminine = feminineVehicleIds.contains(type.idName);
        for (final color in type.colors) {
          final vehicle = Vehicle(type.idName)
            ..color = color
            ..heat = 1;
          final localizedColor = (feminine
              ? feminineColors
              : masculineColors)[color];
          expect(localizedColor, isNotNull, reason: '${type.idName} $color');
          expect(
            vehicle.fullName(),
            'Veículo roubado: ${LcsI18n.tr(type.shortName)} $localizedColor',
            reason: '${type.idName} $color',
          );
        }
      }
    },
  );

  test('Portuguese non-stolen colored vehicle names agree too', () {
    final pickup = Vehicle('PICKUP')
      ..color = 'White'
      ..year = 2020;
    expect(pickup.fullName(), 'Picape Branca (2020)');

    final sport = Vehicle('SPORTSCAR')
      ..color = 'Black'
      ..year = 2020;
    expect(sport.fullName(), 'Esportivo Preto (2020)');
  });

  test('English stolen vehicle names retain the original output', () async {
    await LcsI18n.setLocale('en_US');

    final pickup = Vehicle('PICKUP')
      ..color = 'Red'
      ..heat = 1;
    expect(pickup.fullName(), 'Stolen Red Pickup');

    final van = Vehicle('VAN')
      ..color = 'White'
      ..heat = 1;
    expect(van.fullName(), 'Stolen White Van');

    final sport = Vehicle('SPORTSCAR')
      ..color = 'Black'
      ..heat = 1;
    expect(sport.fullName(), 'Stolen Black Sport');
  });
}
