import 'dart:io';

import 'src/save_export.dart';

void main(List<String> args) {
  try {
    var apply = false;
    String? directory;
    for (var i = 0; i < args.length; i++) {
      switch (args[i]) {
        case '--apply':
          apply = true;
        case '--directory':
          if (directory != null || i + 1 == args.length) {
            throw const FormatException('Expected one path after --directory.');
          }
          directory = args[++i];
        case '--help':
          stdout.writeln(
            'Usage: dart run tooling/playtest/cleanup_save_exports.dart '
            '[--directory PATH] [--apply]\n'
            'Lists old lcsna_*.json exports. --apply permanently deletes them.',
          );
          return;
        default:
          throw FormatException('Unknown argument: ${args[i]}');
      }
    }
    final home = Platform.environment['HOME'];
    if (directory == null && (home == null || home.isEmpty)) {
      throw const FormatException('HOME is unset; use --directory.');
    }
    final folder = Directory(directory ?? '$home/Downloads');
    final saves = <SaveExport>[];
    for (final entity in folder.listSync(followLinks: false)) {
      final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (!name.startsWith('lcsna_') || !name.endsWith('.json')) continue;
      saves.add(readSave(File(entity.path)).meta);
    }
    if (saves.isEmpty) {
      stdout.writeln('No matching save exports found.');
      return;
    }
    saves.sort((a, b) {
      final byPlayed = b.played.compareTo(a.played);
      if (byPlayed != 0) return byPlayed;
      final byModified = b.stat.modified.compareTo(a.stat.modified);
      return byModified != 0 ? byModified : a.file.path.compareTo(b.file.path);
    });
    stdout.writeln(
      'Keep: ${saves.first.file.path} (${saves.first.played.toIso8601String()})',
    );
    for (final save in saves.skip(1)) {
      stdout.writeln(
        '${apply ? 'Will delete' : 'Would delete'}: ${save.file.path}',
      );
    }
    if (!apply) {
      stdout.writeln('Dry run: no files deleted. Use --apply to delete.');
      return;
    }
    for (final save in saves) {
      final type = FileSystemEntity.typeSync(
        save.file.path,
        followLinks: false,
      );
      final stat = save.file.statSync();
      if (type != FileSystemEntityType.file ||
          stat.size != save.stat.size ||
          stat.modified != save.stat.modified) {
        throw FileSystemException(
          'File changed since scan; no deletion started',
          save.file.path,
        );
      }
    }
    for (final save in saves.skip(1)) {
      save.file.deleteSync();
    }
    stdout.writeln('Deleted ${saves.length - 1} older export(s).');
  } catch (error) {
    stderr.writeln('Cleanup aborted: $error');
    exitCode = 1;
  }
}
