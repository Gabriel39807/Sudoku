import 'package:flutter/material.dart';
import 'package:flutter_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter_app/features/settings/presentation/settings_screen.dart';
import 'package:flutter_app/features/wheel/application/wheel_provider.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Portuguese and English words are longer than Spanish ones in places. This
/// opens the main screens in every language, on a narrow phone and on a phone on
/// its side, and fails on any text that overflows its box.
class _FakeWheel extends WheelNotifier {
  @override
  WheelState build() => const WheelState(status: WheelStatus.ready, hasFreeSpin: true);
}

Future<void> _open(WidgetTester tester, Widget home, Locale locale, Size size) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_progress': '{"hasSeenIntro":true,"tutorialCompleted":true}',
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [wheelProvider.overrideWith(_FakeWheel.new)],
    child: MaterialApp(
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: home,
    ),
  ));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  final screens = <String, Widget>{'menu': const MenuScreen(), 'settings': const SettingsScreen()};
  for (final code in ['es', 'en', 'pt']) {
    for (final size in [const Size(360, 740), const Size(740, 360)]) {
      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets('$name in $code fits ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
          await _open(tester, screen, Locale(code), size);
          expect(tester.takeException(), isNull);
          if (name == 'menu') {
            expect(find.text({'es': 'Misiones', 'en': 'Missions', 'pt': 'Missões'}[code]!), findsOneWidget);
          }
          await _close(tester);
        });
      }
    }
  }
}
