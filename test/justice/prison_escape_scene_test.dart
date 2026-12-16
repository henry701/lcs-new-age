import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/prison.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import '../test_support.dart';

String _consoleLine(int y) =>
    console.buffer[y].map((character) => character.glyph).join().trim();

List<String> _visibleLines() => [
  for (var row = 0; row < console.height; row++)
    if (_consoleLine(row).isNotEmpty) _consoleLine(row),
];

class _PrisonWorld {
  _PrisonWorld({
    required this.prison,
    required this.camp,
    required this.otherCamp,
  });

  final Site prison;
  final Site camp;
  final Site otherCamp;
}

_PrisonWorld _createWorld() {
  final city = City('Seattle, WA', 'SEA', '');
  gameState.cities.add(city);
  final district = city.addDistrict('Justiça', 'Justiça');
  final prison = Site(SiteType.prison, city, district);
  district.sites.add(prison);
  final camp = Site(SiteType.homelessEncampment, city, district);
  district.sites.add(camp);

  final otherCity = City('Los Angeles, CA', 'LA', '');
  gameState.cities.add(otherCity);
  final otherDistrict = otherCity.addDistrict('Comércio', 'Comércio');
  final otherCamp = Site(SiteType.homelessEncampment, otherCity, otherDistrict);
  otherDistrict.sites.add(otherCamp);

  return _PrisonWorld(prison: prison, camp: camp, otherCamp: otherCamp);
}

Creature _prisoner(
  String name,
  Site prison, {
  int juice = 600,
  int? hireId,
  int disguiseSkill = 0,
}) {
  return Creature()
    ..name = name
    ..juice = juice
    ..hireId = hireId
    ..location = prison
    ..rawSkill[Skill.disguise] = disguiseSkill;
}

void _expectLinesFitConsole(List<String> lines) {
  for (final line in lines) {
    expect(line.length, lessThanOrEqualTo(console.width), reason: line);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    gameState = GameState();
    LcsI18n.reset();
    console.injectedKeys.clear();
    console.lastKey = null;
    erase();
  });

  tearDown(() {
    console.injectedKeys.clear();
    console.lastKey = null;
    LcsI18n.reset();
    erase();
  });

  test(
    'English prison escape shows experience once then the escape notice',
    () async {
      await LcsI18n.initialize('en_US');
      final world = _createWorld();
      final prisoner = _prisoner(
        'Dylan Bump',
        world.prison,
        hireId: 1,
        disguiseSkill: 100,
      );
      reseedRNG(seed: 1);

      final scene = prisonScene(prisoner);
      await pumpEventQueue();
      final experienceScreen = _visibleLines();
      expect(experienceScreen, [
        'Dylan Bump puts on smuggled street clothes and calmly walks out of '
            'prison.',
      ]);
      expect(prisoner.location, world.prison);
      expect(prisoner.juice, 600);
      expect(prisoner.wantedForCrimes[Crime.escapingPrison], 0);

      console.injectKey('Enter');
      await pumpEventQueue();
      final escapeScreen = _visibleLines();
      expect(escapeScreen, ['Dylan Bump escaped from prison! (+50 juice)']);
      expect(escapeScreen, isNot(experienceScreen));
      expect(escapeScreen.join(' '), isNot(contains('walks out of prison')));
      expect(prisoner.location, world.camp);
      expect(prisoner.clothing.typeName, 'CLOTHING_CLOTHES');
      expect(prisoner.juice, 650);
      expect(prisoner.wantedForCrimes[Crime.escapingPrison], 1);
      expect(prisoner.heat, greaterThanOrEqualTo(20));

      console.injectKey('Enter');
      await pumpEventQueue();
      await scene;
      expect(_visibleLines(), isEmpty);
    },
  );

  test('pt_BR long prisoner names wrap on both escape screens', () async {
    await LcsI18n.initialize('pt_BR');
    final world = _createWorld();
    const name = 'Alexandria Bartholomew Bumpington-Smythe Senior III';
    final prisoner = _prisoner(
      name,
      world.prison,
      hireId: 1,
      disguiseSkill: 100,
    );
    reseedRNG(seed: 1);

    final scene = prisonScene(prisoner);
    await pumpEventQueue();
    final experienceScreen = _visibleLines();
    expect(experienceScreen.length, greaterThan(1));
    expect(
      experienceScreen.join(' '),
      '$name veste roupas comuns contrabandeadas e sai calmamente da prisão.',
    );
    _expectLinesFitConsole(experienceScreen);

    console.injectKey('Enter');
    await pumpEventQueue();
    final escapeScreen = _visibleLines();
    expect(escapeScreen.length, greaterThan(1));
    expect(escapeScreen.join(' '), '$name escapou da prisão! (+50 juice)');
    expect(escapeScreen, isNot(experienceScreen));
    _expectLinesFitConsole(escapeScreen);
    expect(prisoner.location, world.camp);
    expect(prisoner.juice, 650);
    expect(prisoner.wantedForCrimes[Crime.escapingPrison], 1);

    console.injectKey('Enter');
    await pumpEventQueue();
    await scene;
    expect(_visibleLines(), isEmpty);
  });

  test(
    'riot escape moves and criminalizes only non-sleeper prisoners',
    () async {
      await LcsI18n.initialize('en_US');
      final world = _createWorld();
      final prisoner = _prisoner('Dylan Bump', world.prison, juice: 250);
      final friend = Creature()
        ..name = 'Alice'
        ..location = world.prison;
      final sleeper = Creature()
        ..name = 'Sleeper'
        ..location = world.prison
        ..sleeperAgent = true;
      final outsider = Creature()
        ..name = 'Outsider'
        ..location = world.otherCamp;
      pool.addAll([prisoner, friend, sleeper, outsider]);
      reseedRNG(seed: 7);

      final scene = prisonScene(prisoner);
      await pumpEventQueue();
      expect(_visibleLines(), [
        'Dylan Bump leads a riot with dozens of prisoners chanting the LCS '
            'slogan!',
      ]);

      console.injectKey('Enter');
      await pumpEventQueue();
      expect(_visibleLines(), [
        'Dylan Bump escaped from prison! (+50 juice)',
        'Another imprisoned LCS member also gets out!',
      ]);
      expect(prisoner.location, world.camp);
      expect(prisoner.juice, 300);
      expect(friend.location, world.camp);
      expect(friend.wantedForCrimes[Crime.escapingPrison], 1);
      expect(sleeper.location, world.prison);
      expect(sleeper.wantedForCrimes[Crime.escapingPrison], 0);
      expect(outsider.location, world.otherCamp);
      expect(outsider.wantedForCrimes[Crime.escapingPrison], 0);

      console.injectKey('Enter');
      await pumpEventQueue();
      await scene;
      expect(_visibleLines(), isEmpty);
    },
  );

  test('pt_BR riot escape reports multiple escaped friends', () async {
    await LcsI18n.initialize('pt_BR');
    final world = _createWorld();
    final prisoner = _prisoner('Dylan Bump', world.prison, juice: 250);
    final firstFriend = Creature()
      ..name = 'Alice'
      ..location = world.prison;
    final secondFriend = Creature()
      ..name = 'Bob'
      ..location = world.prison;
    pool.addAll([prisoner, firstFriend, secondFriend]);
    reseedRNG(seed: 7);

    final scene = prisonScene(prisoner);
    await pumpEventQueue();
    expect(_visibleLines(), [
      'Dylan Bump lidera um motim com dezenas de presos gritando o lema do '
          'LCS!',
    ]);

    console.injectKey('Enter');
    await pumpEventQueue();
    expect(_visibleLines(), [
      'Dylan Bump escapou da prisão! (+50 juice)',
      '2 outros membros do LCS escapam no motim!',
    ]);
    expect(firstFriend.location, world.camp);
    expect(firstFriend.wantedForCrimes[Crime.escapingPrison], 1);
    expect(secondFriend.location, world.camp);
    expect(secondFriend.wantedForCrimes[Crime.escapingPrison], 1);
    expect(prisoner.location, world.camp);
    expect(prisoner.juice, 300);

    console.injectKey('Enter');
    await pumpEventQueue();
    await scene;
    expect(_visibleLines(), isEmpty);
  });

  test('normal prison scene remains unchanged and does not escape', () async {
    await LcsI18n.initialize('en_US');
    final world = _createWorld();
    final prisoner = Creature()
      ..name = 'Dylan Bump'
      ..juice = 100
      ..rawAttributes[Attribute.heart] = 100
      ..location = world.prison;
    reseedRNG(seed: 1);

    final scene = prisonScene(prisoner);
    await pumpEventQueue();
    expect(_visibleLines(), [
      'Dylan Bump thinks up new protest songs while in prison.',
    ]);

    console.injectKey('Enter');
    await pumpEventQueue();
    final resultScreen = _visibleLines();
    expect(
      resultScreen.join(' '),
      equals(
        'Dylan Bump thinks up new protest songs while in prison. '
        '(+20 juice)',
      ),
    );
    expect(resultScreen.join(' '), isNot(contains('escaped from prison')));

    console.injectKey('Enter');
    await pumpEventQueue();
    await scene;
    expect(_visibleLines(), isEmpty);
    expect(prisoner.location, world.prison);
    expect(prisoner.wantedForCrimes[Crime.escapingPrison], 0);
  });
}
