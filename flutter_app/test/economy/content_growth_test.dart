import 'dart:io';

import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards for adding content: whatever a player already has must stay put.
///
/// After adding pieces, record them with:
///   UPDATE_CONTENT=1 flutter test test/economy/content_growth_test.dart
void main() {
  /// One line per piece: where it comes from. Prices are free to change.
  Map<String, String> current() => {
        for (final kind in LookKind.values)
          for (final id in LookUnlocks.ids(kind))
            '${kind.name}:$id': () {
              final rule = LookUnlocks.of(kind, id);
              final source = rule.free
                  ? 'free'
                  : rule.gems != null
                      ? 'gems'
                      : rule.label;
              // Palettes are saved by position, so the name pins the position.
              return kind == LookKind.palette ? '$source|${LookUnlocks.nameOf(kind, id)}' : source;
            }(),
      };

  final file = File('test/fixtures/content_rules.tsv');

  test('no shipped piece disappears, moves or changes how it is won', () {
    final now = current();
    if (Platform.environment['UPDATE_CONTENT'] == '1') {
      file.writeAsStringSync('${now.entries.map((e) => '${e.key}\t${e.value}').join('\n')}\n');
    }
    final changed = [
      for (final line in file.readAsLinesSync())
        if (now[line.split('\t')[0]] != line.split('\t')[1]) '$line  ->  ${now[line.split('\t')[0]]}',
    ];
    expect(changed, isEmpty);
    expect(file.readAsLinesSync().length, now.length, reason: 'New pieces: record them (see above).');
  });

  test('every level rule can be reached', () {
    for (final kind in LookKind.values) {
      for (final id in LookUnlocks.ids(kind)) {
        final level = LookUnlocks.of(kind, id).level;
        if (level != null) expect(level, inInclusiveRange(1, 99), reason: '${kind.name}:$id');
      }
    }
  });

  test('ordinary palettes stay below the slots of the special ones', () {
    expect(AppPalette.all.length, lessThanOrEqualTo(100));
  });

  test('every background has its picture', () {
    for (final background in [...BackgroundCatalog.all, ...BackgroundCatalog.specials]) {
      expect(File(background.assetPath).existsSync(), isTrue, reason: background.id);
    }
  });
}
