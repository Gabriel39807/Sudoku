import 'package:flutter/material.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_app/shared/widgets/candy_kitty.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Locale locale = const Locale('es')}) => MaterialApp(
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  for (final size in [40.0, 160.0, 400.0]) {
    for (final mood in KittyMood.values) {
      testWidgets('Gomi is drawn as $mood at ${size.toInt()} px', (tester) async {
        await tester.pumpWidget(_host(CandyKitty(mood: mood, size: size)));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(CandyKitty)).width, size);
      });
    }
  }

  String shown(WidgetTester tester) => (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

  for (final mood in KittyMood.values) {
    testWidgets('$mood plays its rendered animation, and a still one with animations off', (tester) async {
      await tester.pumpWidget(_host(CandyKitty(mood: mood)));
      expect(shown(tester), 'assets/gomi/${mood.name}.webp');
      await tester.pumpWidget(_host(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: CandyKitty(mood: mood),
      )));
      expect(shown(tester), 'assets/gomi/${mood.name}_still.webp');
    });
  }

  testWidgets('changing the mood in the middle of an animation does not throw', (tester) async {
    await tester.pumpWidget(_host(const CandyKitty(mood: KittyMood.idle)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(_host(const CandyKitty(mood: KittyMood.cheer)));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(_host(const CandyKitty(mood: KittyMood.sad)));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing Gomi leaves no animation running', (tester) async {
    await tester.pumpWidget(_host(const CandyKitty(mood: KittyMood.happy)));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(_host(const SizedBox()));
    // A ticker left behind would make this settle never finish.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen with animations switched off keeps Gomi still', (tester) async {
    await tester.pumpWidget(_host(const TickerMode(enabled: false, child: CandyKitty())));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final entry in {'es': 'Gomi, tu gatito de caramelo', 'en': 'Gomi, your candy kitty', 'pt': 'Gomi, seu gatinho de doce'}.entries) {
    testWidgets('Gomi is described to screen readers in ${entry.key}', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const CandyKitty(), locale: Locale(entry.key)));
      await tester.pump();
      expect(find.bySemanticsLabel(entry.value), findsOneWidget);
      handle.dispose();
    });
  }

  testWidgets('a short, wide window shrinks Gomi instead of overflowing', (tester) async {
    tester.view.physicalSize = const Size(740, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(const CandyKitty(size: 400)));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(CandyKitty)).height, lessThanOrEqualTo(200));
  });
}
