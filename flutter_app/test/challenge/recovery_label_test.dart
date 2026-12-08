import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/domain/trophy_collection.dart';
import 'package:flutter_app/features/challenge/presentation/trophy_modal.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the free daily recovery does not promise an ad it never shows', (tester) async {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    SharedPreferences.setMockInitialValues({
      'trophy_collection': jsonEncode([TrophyCollection.dateKey(now)]),
      'onboarding_progress': jsonEncode({'installDate': TrophyCollection.dateKey(lastMonth)}),
    });
    tester.view.physicalSize = const Size(711, 1138);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) =>
                TextButton(onPressed: () => showTrophyModal(context), child: const Text('abrir')),
          ),
        ),
      ),
    ));
    Future<void> wait() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.tap(find.text('abrir'));
    await wait();
    await tester.tap(find.byTooltip('Mes anterior'));
    await wait();
    await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('trophy-calendar')), matching: find.text('1')));
    await wait();

    expect(find.widgetWithText(CandyBanner, 'RECUPERAR DESAFÍO'), findsOneWidget);
    expect(find.textContaining('ANUNCIO'), findsNothing);
    expect(find.widgetWithText(CandyButton, 'GRATIS HOY'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
