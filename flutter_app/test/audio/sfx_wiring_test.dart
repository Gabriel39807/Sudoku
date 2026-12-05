import 'package:flutter/material.dart';
import 'package:flutter_app/core/audio/audio_events.dart';
import 'package:flutter_app/core/audio/sfx.dart';
import 'package:flutter_app/features/campaign/presentation/widgets/level_complete/stars_row.dart';
import 'package:flutter_app/shared/widgets/candy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final heard = <AudioEvent>[];
  setUp(() {
    heard.clear();
    Sfx.player = heard.add;
  });
  tearDown(() => Sfx.player = null);

  testWidgets('candy buttons click', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(home: Center(child: CandyButton(label: 'JUGAR', onPressed: () => taps++))));
    await tester.tap(find.text('JUGAR'));
    expect(taps, 1);
    expect(heard, [AudioEvent.uiClick]);
  });

  testWidgets('each lit star rings as it lands', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Center(child: StarsRow(stars: 2, isPlatinum: false))));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(heard, [AudioEvent.star, AudioEvent.star]);
    await tester.pumpWidget(const SizedBox());
  });
}
