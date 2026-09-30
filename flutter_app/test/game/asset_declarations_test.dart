import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every folder under `assets/boards/` that contains files must be declared in
/// `pubspec.yaml`, otherwise the boards are not bundled and loading them fails
/// at runtime with "Unable to load asset".
void main() {
  test('every non-empty assets/boards folder is declared in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared = RegExp(r'^\s*-\s*(assets/boards/\S+)\s*$', multiLine: true)
        .allMatches(pubspec)
        .map((m) => m.group(1)!)
        .toSet();

    final root = Directory('assets/boards');
    final foldersWithFiles = <String>{};
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File) continue;
      final normalized = entity.path.replaceAll('\\', '/');
      if (!normalized.endsWith('.json')) continue;
      final folder = normalized.substring(0, normalized.lastIndexOf('/') + 1);
      foldersWithFiles.add(folder);
    }

    expect(foldersWithFiles, isNotEmpty);
    final missing = foldersWithFiles.difference(declared);
    expect(missing, isEmpty, reason: 'undeclared board folders: $missing');
  });

  test('every asset folder declared in pubspec.yaml exists and has files', () {
    // Git does not version empty folders, so a declared empty folder breaks
    // the build on a fresh clone ("unable to find directory entry").
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared = RegExp(r'^\s*-\s*(assets/\S.*?/)\s*$', multiLine: true)
        .allMatches(pubspec)
        .map((m) => m.group(1)!);

    final problems = <String>[];
    for (final folder in declared) {
      final dir = Directory(folder);
      if (!dir.existsSync()) {
        problems.add('missing: $folder');
      } else if (dir.listSync().whereType<File>().isEmpty) {
        problems.add('empty: $folder');
      }
    }
    expect(problems, isEmpty);
  });
}
