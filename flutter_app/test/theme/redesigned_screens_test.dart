import 'package:flutter/material.dart';
import 'package:flutter_app/features/profile/presentation/profile_screen.dart';
import 'package:flutter_app/features/progression/presentation/missions_screen.dart';
import 'package:flutter_app/features/stats/presentation/achievements_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(WidgetTester tester, Widget screen, Size size) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
  await tester.pump(const Duration(seconds: 2));
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  for (final size in const [Size(360, 780), Size(900, 1400)]) {
    testWidgets('missions have their own screen with progress ($size)', (tester) async {
      await _open(tester, const MissionsScreen(), size);
      expect(find.text('MISIONES'), findsOneWidget);
      expect(find.text('0 de 3 completadas'), findsOneWidget);
      expect(find.byType(CandyPanel), findsWidgets);
      await _close(tester);
    });

    testWidgets('achievements show summary and medals ($size)', (tester) async {
      await _open(tester, const AchievementsScreen(), size);
      expect(find.text('0%'), findsWidgets);
      expect(find.byKey(const ValueKey('achievement-medal')), findsWidgets);
      await _close(tester);
    });

    testWidgets('the profile keeps every figure ($size)', (tester) async {
      await _open(tester, const ProfileScreen(), size);
      for (final label in [
        'Victorias', 'Derrotas', 'Winrate', 'Racha máxima', 'Victorias perfectas',
        'Pistas usadas', 'Combo máximo', 'Notas usadas', 'Fácil', 'Medio', 'Difícil',
        'Experto', 'Malvado', '???',
      ]) {
        expect(find.text(label, skipOffstage: false), findsWidgets, reason: label);
      }
      expect(find.text('NIVEL 1'), findsOneWidget);
      await _close(tester);
    });
  }
}
