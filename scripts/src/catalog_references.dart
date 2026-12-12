import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

// Indirect references keep existing translations alive. Internal literals
// must not create translation requests.
class _References extends RecursiveAstVisitor<void> {
  final keys = <String>{};

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    keys.add(node.value);
  }

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    final value = node.stringValue;
    if (value != null) keys.add(value);
  }
}

Future<void> main(List<String> args) async {
  final references = _References();
  final files = Directory(
    args.single,
  ).list(recursive: true, followLinks: false);
  await for (final file in files) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    final result = parseString(
      content: await file.readAsString(),
      path: file.path,
    );
    result.unit.accept(references);
  }
  stdout.write(jsonEncode(references.keys.toList()));
}
