import 'package:flutter/material.dart';
import 'package:flutter_app/app/router/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every screen and tab, on every screen shape, with no layout or build errors.
/// A new route goes in [routes] so it is covered too.
void main() {
  const routes = [
    '/', '/difficulty', '/stats', '/achievements', '/settings', '/profile', '/customization', '/shop', //
    '/daily', '/campaign', '/academy', '/lucky-wheel', '/intro', '/gradual-unlock', //
    '/legal/privacy', '/legal/terms', '/legal/odds', '/legal/licenses', '/legal/purchases', '/legal/ads',
  ];
  const sizes = {
    'tablet': Size(1138, 711),
    'phone': Size(360, 740),
    'small phone': Size(320, 568),
    'phone landscape': Size(740, 360),
  };
  for (final size in sizes.entries) {
    for (final level in [1, 120]) {
      testWidgets('${size.key}, level $level: no screen breaks', (tester) async {
        SharedPreferences.setMockInitialValues({'progression_level': level});
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final errors = <String>{};
        var current = '';
        final report = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(
            '$current: ${details.toDiagnosticsNode().toStringDeep().split('\n').take(8).join(' ')}');

        await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: goRouter)));
        for (final route in routes) {
          current = route;
          goRouter.go(route);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 600));
          }
          final tabs = find.byType(Tab);
          for (var i = 0; i < tabs.evaluate().length; i++) {
            current = '$route tab $i';
            await tester.tap(tabs.at(i), warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 600));
            await tester.pump(const Duration(milliseconds: 600));
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
        FlutterError.onError = report;

        expect(errors, isEmpty);
      });
    }
  }
}
