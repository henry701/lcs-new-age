import 'dart:convert';
import 'dart:io';

class SaveExport {
  const SaveExport(this.file, this.played, this.stat);

  final File file;
  final DateTime played;
  final FileStat stat;
}

typedef ParsedSave = ({SaveExport meta, Map<String, dynamic> data});

ParsedSave readSave(File file) {
  final type = FileSystemEntity.typeSync(file.path, followLinks: false);
  if (type != FileSystemEntityType.file) {
    throw FormatException('Not a regular file: ${file.path}');
  }
  final before = file.statSync();
  final Object? data = jsonDecode(file.readAsStringSync());
  final after = file.statSync();
  if (before.size != after.size || before.modified != after.modified) {
    throw FileSystemException('File changed while reading', file.path);
  }
  if (data is! Map<String, dynamic> ||
      data['gameId'] is! String ||
      (data['gameId'] as String).isEmpty ||
      data['version'] is! String ||
      data['lastPlayed'] is! String ||
      data['saveData'] is! Map<String, dynamic>) {
    throw FormatException('Invalid save export structure: ${file.path}');
  }
  final saveData = data['saveData'] as Map<String, dynamic>;
  final Object? uniqueGameId = saveData['uniqueGameId'];
  if (uniqueGameId?.toString() != data['gameId']) {
    throw FormatException('Mismatched game ID: ${file.path}');
  }
  final played = DateTime.tryParse(data['lastPlayed'] as String);
  if (played == null) {
    throw FormatException('Invalid lastPlayed in ${file.path}');
  }
  return (meta: SaveExport(file, played, after), data: saveData);
}
