import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory downloads;
  final script = File(
    'tooling/playtest/cleanup_save_exports.dart',
  ).absolute.path;

  setUp(() async {
    downloads = Directory.systemTemp.createTempSync('lcs-save-cleanup-');
  });

  tearDown(() async {
    if (downloads.existsSync()) downloads.deleteSync(recursive: true);
  });

  Future<File> save(String name, String played, {String id = '123'}) async {
    final file = File('${downloads.path}/$name');
    await file.writeAsString(
      jsonEncode({
        'gameId': id,
        'version': '1.5.5',
        'lastPlayed': played,
        'saveData': {'uniqueGameId': int.parse(id)},
      }),
    );
    return file;
  }

  Future<ProcessResult> run([List<String> arguments = const []]) => Process.run(
    'dart',
    [script, '--directory', downloads.path, ...arguments],
  );

  test('dry run leaves all files and chooses latest game timestamp', () async {
    final older = await save('lcsna_old.json', '2026-12-01T12:00:00');
    final latest = await save('lcsna_latest.json', '2026-12-04T12:00:00');
    older.setLastModifiedSync(DateTime(2026, 12, 5));
    final result = await run();
    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(result.stdout, contains('lcsna_latest.json'));
    expect(older.existsSync(), isTrue);
    expect(latest.existsSync(), isTrue);
  });

  test(
    'apply keeps the newest save globally and preserves unrelated files',
    () async {
      final old = await save('lcsna_old.json', '2026-12-01T12:00:00');
      final other = await save(
        'lcsna_other.json',
        '2026-12-02T12:00:00',
        id: '456',
      );
      final newest = await save('lcsna_latest.json', '2026-12-04T12:00:00');
      final unrelated = File('${downloads.path}/notes.json')
        ..writeAsStringSync('{}');
      final result = await run(['--apply']);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(old.existsSync(), isFalse);
      expect(other.existsSync(), isFalse);
      expect(newest.existsSync(), isTrue);
      expect(unrelated.existsSync(), isTrue);
    },
  );

  test('invalid candidate aborts before deleting any file', () async {
    final old = await save('lcsna_old.json', '2026-12-01T12:00:00');
    final newest = await save('lcsna_latest.json', '2026-12-04T12:00:00');
    File('${downloads.path}/lcsna_bad.json').writeAsStringSync('{');
    final result = await run(['--apply']);
    expect(result.exitCode, isNot(0));
    expect(old.existsSync(), isTrue);
    expect(newest.existsSync(), isTrue);
  });

  test('refuses symlink candidates and preserves their targets', () async {
    final old = await save('lcsna_old.json', '2026-12-01T12:00:00');
    final target = await save('other.json', '2026-12-04T12:00:00');
    Link('${downloads.path}/lcsna_link.json').createSync(target.path);
    final result = await run(['--apply']);
    expect(result.exitCode, isNot(0));
    expect(old.existsSync(), isTrue);
    expect(target.existsSync(), isTrue);
  });

  test('no candidate is a safe no-op', () async {
    final result = await run(['--apply']);
    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(downloads.listSync(), isEmpty);
  });
}
