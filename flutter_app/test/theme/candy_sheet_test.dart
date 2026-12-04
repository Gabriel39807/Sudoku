import 'package:flutter/material.dart';
import 'package:flutter_app/features/cosmetics/presentation/customization_screen.dart';
import 'package:flutter_app/features/learning/presentation/academy_screen.dart';
import 'package:flutter_app/features/profile/presentation/profile_screen.dart';
import 'package:flutter_app/features/settings/presentation/settings_screen.dart';
import 'package:flutter_app/features/stats/presentation/achievements_screen.dart';
import 'package:flutter_app/features/stats/presentation/stats_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const screens = <String, Widget>{
    'achievements': AchievementsScreen(),
    'customization': CustomizationScreen(),
    'academy': AcademyScreen(),
    'profile': ProfileScreen(),
    'settings': SettingsScreen(),
    'stats': StatsScreen(),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name sits on a solid sheet, readable over the landscape', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(CandySheet), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
