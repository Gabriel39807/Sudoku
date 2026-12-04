import 'package:flutter/material.dart';
import 'package:flutter_app/app/theme/theme.dart';
import 'package:flutter_app/core/theme/game_background_wrapper.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('every page is drawn over its own landscape', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        navigatorKey: navigatorKey,
        theme: buildTheme(AppPalette.classic),
        home: const Scaffold(),
      ),
    ));

    expect(find.byType(GameBackgroundWrapper), findsOneWidget);

    navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();

    expect(find.byType(GameBackgroundWrapper), findsOneWidget);
    expect(find.byType(GameBackgroundWrapper, skipOffstage: false), findsNWidgets(2));
  });

  test('scaffolds and app bars let the landscape show', () {
    final theme = buildTheme(AppPalette.classic);

    expect(theme.scaffoldBackgroundColor, Colors.transparent);
    expect(theme.appBarTheme.backgroundColor, Colors.transparent);
  });

  for (final background in GameBackgroundTheme.values) {
    test('${background.id}: white text reads on the sky and the horizon is alive', () {
      final top = background.gradientColors.first;
      final horizon = background.gradientColors.last;

      // WCAG contrast of white against the top of the sky, where titles sit.
      expect(1.05 / (top.computeLuminance() + 0.05), greaterThanOrEqualTo(4.5));
      expect(horizon.computeLuminance(), greaterThan(0.15));
    });
  }
}
