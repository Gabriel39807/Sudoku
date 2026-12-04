import 'package:flutter/material.dart';
import 'package:flutter_app/core/audio/audio_settings.dart';
import 'package:flutter_app/features/settings/domain/settings_model.dart';
import 'package:flutter_app/features/settings/presentation/settings_screen.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in [const Size(1138, 711), const Size(360, 740)]) {
    testWidgets('settings are grouped in candy panels and fit ${size.width.toInt()} px',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: SettingsScreen())));
      await tester.pumpAndSettle();
      expect(find.byType(CandyPanel), findsWidgets);
      expect(find.text('Clásico'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sound can be turned off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const MaterialApp(home: SettingsScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sonido'));
    await tester.pumpAndSettle();
    expect(container.read(audioSettingsProvider).muted, isTrue);
  });

  testWidgets('the chosen mode reads white on a bright color', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: SettingsScreen())));
    await tester.pumpAndSettle();
    final style = tester
        .widget<SegmentedButton<AssistMode>>(find.byType(SegmentedButton<AssistMode>))
        .style!;
    const selected = {WidgetState.selected};
    expect(style.foregroundColor?.resolve(selected), Colors.white);
    expect(style.backgroundColor?.resolve(selected), CandyColors.pink);
  });
}
