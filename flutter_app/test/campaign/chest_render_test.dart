import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/campaign/domain/chest.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/kawaii_chest.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String> _shown(WidgetTester tester, Color color, double open) async {
  await tester.pumpWidget(MaterialApp(home: Center(child: KawaiiChest(color: color, open: open))));
  return (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;
}

void main() {
  testWidgets('each kind of chest has its own rendered colour', (tester) async {
    for (final type in ChestType.values) {
      expect(await _shown(tester, chestColorFor(type), 0), 'assets/chests/${type.name}_0.webp');
    }
    expect(await _shown(tester, CandyColors.gold, 0), 'assets/chests/gold_0.webp');
  });

  testWidgets('the lid goes up in rendered steps', (tester) async {
    final seen = <String>[];
    for (final open in [0.0, 0.15, 0.35, 0.6, 0.8, 1.0]) {
      seen.add(await _shown(tester, CandyColors.blue, open));
    }
    expect(seen, [for (var i = 0; i < 6; i++) 'assets/chests/mini_$i.webp']);
    expect(await _shown(tester, CandyColors.blue, 0.97), 'assets/chests/mini_5.webp');
  });

  test('every frame of every colour ships with the app', () {
    for (final name in [...ChestType.values.map((t) => t.name), 'gold']) {
      for (var i = 0; i < 6; i++) {
        expect(File('assets/chests/${name}_$i.webp').existsSync(), isTrue, reason: '${name}_$i');
      }
    }
  });
}
