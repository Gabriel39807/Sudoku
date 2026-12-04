import 'package:flutter/material.dart';
import 'package:flutter_app/features/challenge/presentation/trophy_modal.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in [const Size(1138, 711), const Size(711, 1138), const Size(360, 640)]) {
    testWidgets('candy trophy calendar fits ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                  onPressed: () => showTrophyModal(context), child: const Text('abrir')),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.widgetWithText(CandyBanner, 'TROFEOS'), findsOneWidget);
      expect(find.byTooltip('Mes anterior'), findsOneWidget);
      expect(find.byTooltip('Mes siguiente'), findsOneWidget);
      expect(find.text('Completado'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // The close button never sits on top of the calendar.
      expect(
        tester.getRect(find.byTooltip('Cerrar'))
            .overlaps(tester.getRect(find.byKey(const ValueKey('trophy-calendar')))),
        isFalse,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
