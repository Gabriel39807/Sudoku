import 'package:flutter/material.dart';
import 'package:flutter_app/features/game/presentation/widgets/revive_offer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<bool?> answer(WidgetTester tester, String button) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showReviveDialog(context, stock: 2),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('accepting returns true', (tester) async {
    expect(await answer(tester, 'REVIVIR (2)'), isTrue);
  });

  testWidgets('declining returns false', (tester) async {
    expect(await answer(tester, 'NO, GRACIAS'), isFalse);
  });
}
