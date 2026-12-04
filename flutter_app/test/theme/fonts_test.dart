import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_app/app/theme/theme.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('both fonts ship inside the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final name in ['Fredoka', 'Baloo2']) {
      expect(File('assets/fonts/$name.ttf').existsSync(), isTrue);
      expect(pubspec, contains('assets/fonts/$name.ttf'));
    }
  });

  test('body text is Fredoka and screen titles are Baloo 2', () {
    final theme = buildTheme(AppPalette.classic);
    expect(theme.textTheme.bodyMedium?.fontFamily, CandyFonts.body);
    expect(theme.textTheme.displayLarge?.fontFamily, CandyFonts.display);
    expect(theme.appBarTheme.titleTextStyle?.fontFamily, CandyFonts.display);
  });

  testWidgets('ribbons use the display font', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CandyBanner('TIENDA'))));
    expect(tester.widget<Text>(find.text('TIENDA')).style?.fontFamily, CandyFonts.display);
  });
}
