import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('political names are repaired across a legacy save round trip', () {
    final raw =
        jsonDecode(File('test/saves/moe_1_5.json').readAsStringSync())
            as Map<String, dynamic>;
    final save = SaveFile.fromJson(raw);
    final politics = save.saveData['politics'] as Map<String, dynamic>;
    final court = politics['courtName'] as List<dynamic>;
    final executive = politics['execName'] as Map<String, dynamic>;
    (court[0] as Map<String, dynamic>)['first'] =
        'Ren\u00c3\u0083\u00c2\u00a9e';
    (executive['president'] as Map<String, dynamic>)['first'] =
        'Jos\u00c3\u00a9';

    gameState = GameState.fromJson(save.saveData);
    expect(gameState.politics.courtName[0].first, 'Renée');
    expect(gameState.politics.execName[Exec.president]!.first, 'José');

    final encoded = jsonEncode(gameState.toJson());
    gameState = GameState.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    expect(gameState.politics.courtName[0].first, 'Renée');
    expect(gameState.politics.execName[Exec.president]!.first, 'José');
    expect(jsonEncode(gameState.toJson()), encoded);
  });
}
