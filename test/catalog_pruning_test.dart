import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory project;

  Future<ProcessResult> extract(List<String> args) => Process.run('dart', [
    '--packages=${File('.dart_tool/package_config.json').absolute.path}',
    File('scripts/find_translatable_strings.dart').absolute.path,
    ...args,
  ], workingDirectory: project.path);

  setUp(() async {
    project = await Directory.systemTemp.createTemp('lcs-catalog-');
    addTearDown(() => project.delete(recursive: true));
    await Directory('${project.path}/lib/l10n').create(recursive: true);
    await Directory('${project.path}/assets/xml').create(recursive: true);
    await File('${project.path}/assets/xml/creatures.xml').writeAsString('''
<creatures>
  <creaturetype idname="CREATURE_EXAMPLE">
    <type_name>Servant</type_name>
    <encounter_name>Army Veteran</encounter_name>
    <encounter_name>Truck Driver</encounter_name>
    <gender>not a display name</gender>
  </creaturetype>
</creatures>
''');
  });

  test('extracts creature types and all their encounter aliases', () async {
    final result = await extract([
      '--json',
      '--glob=creature/creature_type_xml.dart',
    ]);
    expect(result.exitCode, 0, reason: result.stderr.toString());
    final records = (jsonDecode(result.stdout as String) as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      records.map((e) => e['text']),
      unorderedEquals(['Servant', 'Army Veteran', 'Truck Driver']),
    );
  });

  test(
    'pruning keeps referenced catalog entries without adding internal strings',
    () async {
      await File('${project.path}/lib/screen.dart').writeAsString(r'''
const hidden = 'CACHE_KEY';
const options = ['Safe', 'Likely\nSurveillance', 'FREE'];
const title = 'News from our {gender} '
    'in the White House: {position:color}';
const role = 'Sleeper';
// Old caption: 'Obsolete spelling'
''');
      const keep = {
        'Servant': 'Criado',
        'Truck Driver': 'Caminhoneiro',
        'Safe': 'Cofre',
        'Likely\nSurveillance': 'Vigilância\nprovável',
        'FREE': 'LIVRE',
        'News from our {gender} in the White House: {position}': 'Notícias',
        'Sleeper (female)': 'Infiltrada',
      };
      await File(
        '${project.path}/lib/l10n/app_pt_BR_part01.arb',
      ).writeAsString(jsonEncode({...keep, 'Obsolete spelling': 'Obsoleto'}));

      final partial = await extract(['--prune-dead', '--glob=screen.dart']);
      expect(partial.exitCode, isNot(0));
      final result = await extract(['--prune-dead']);
      expect(result.exitCode, 0, reason: result.stderr.toString());
      final catalog = <String, dynamic>{};
      await for (final file in Directory('${project.path}/lib/l10n').list()) {
        if (file is File && file.path.contains('app_pt_BR_')) {
          catalog.addAll(
            jsonDecode(await file.readAsString()) as Map<String, dynamic>,
          );
        }
      }
      for (final entry in keep.entries) {
        expect(catalog[entry.key], entry.value, reason: entry.key);
      }
      expect(catalog, isNot(contains('CACHE_KEY')));
      expect(catalog, isNot(contains('Obsolete spelling')));
    },
  );
}
