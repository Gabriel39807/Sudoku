import 'package:flutter/material.dart';
import 'package:flutter_app/app/router/router.dart';
import 'package:flutter_app/features/learning/presentation/academy_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the academy has its own way back', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: AcademyScreen())));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip('Volver'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the result screen MENÚ button goes back to the menu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1138, 711);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> wait() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 600));
      }
    }

    String location() => goRouter.routerDelegate.currentConfiguration.matches.map((m) => m.matchedLocation).join(' > ');

    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: goRouter)));
    await wait();
    goRouter.push('/stats');
    await wait();
    goRouter.push('/victory', extra: 'easy');
    await wait();
    debugPrint('before: ${location()}');
    await tester.ensureVisible(find.text('MENÚ'));
    await wait();
    await tester.tap(find.text('MENÚ'));
    await wait();
    await wait();
    debugPrint('after: ${location()} | victory buttons: ${find.text('MENÚ').evaluate().length}');
    expect(find.text('MENÚ'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
