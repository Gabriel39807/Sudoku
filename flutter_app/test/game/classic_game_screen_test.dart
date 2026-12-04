import 'package:flutter/material.dart';
import 'package:flutter_app/core/audio/audio_service.dart';
import 'package:flutter_app/features/game/presentation/game_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../campaign/support/campaign_harness.dart';

void main() {
  testWidgets('the classic game opens without errors', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [audioServiceProvider.overrideWith(SilentAudio.new)],
      child: const MaterialApp(home: GameScreen(difficulty: 'easy')),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
