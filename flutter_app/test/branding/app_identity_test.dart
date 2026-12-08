// The name and the icon a player sees outside the game.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_app/features/legal/domain/legal_info.dart';
import 'package:flutter_test/flutter_test.dart';

const _name = 'Sugardoku';
const _res = 'android/app/src/main/res';
const _densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

String _read(String path) => File(path).readAsStringSync();

class _Png {
  _Png(this.width, this.height, this.rgba);
  final int width;
  final int height;
  final ByteData rgba;

  int _byte(int x, int y, int channel) => rgba.getUint8((y * width + x) * 4 + channel);
  int red(int x, int y) => _byte(x, y, 0);
  int green(int x, int y) => _byte(x, y, 1);
  int blue(int x, int y) => _byte(x, y, 2);
  int alpha(int x, int y) => _byte(x, y, 3);

  /// Distance from the centre to the farthest visible pixel, as a part of the width.
  double get reach {
    var farthest = 0.0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (alpha(x, y) < 128) continue;
        final dx = x + 0.5 - width / 2, dy = y + 0.5 - height / 2;
        farthest = math.max(farthest, math.sqrt(dx * dx + dy * dy));
      }
    }
    return farthest / width;
  }
}

Future<_Png> _png(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  return _Png(image.width, image.height, data!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every platform shows the game name', () {
    expect(LegalInfo.appName, _name);
    expect(_read('android/app/src/main/AndroidManifest.xml'), contains('android:label="$_name"'));
    expect(_read('lib/main.dart'), contains('title: LegalInfo.appName'));
    expect(_read('ios/Runner/Info.plist'),
        matches(RegExp('<key>CFBundleDisplayName</key>\\s*<string>$_name</string>')));
    expect(_read('web/manifest.json'), contains('"name": "$_name"'));
    expect(_read('web/index.html'), contains('<title>$_name</title>'));
    expect(_read('windows/runner/main.cpp'), contains('L"$_name"'));
  });

  test('the launcher icon is ours, in every density', () async {
    for (final MapEntry(key: density, value: scale) in _densities.entries) {
      final icon = await _png('$_res/mipmap-$density/ic_launcher.png');
      final side = (48 * scale).round();
      expect((icon.width, icon.height), (side, side), reason: density);

      // Rounded corners, and our purple behind: Flutter's logo is a pale blue.
      expect(icon.alpha(0, 0), 0, reason: density);
      final x = side ~/ 2, y = side ~/ 14;
      expect(icon.alpha(x, y), 255, reason: density);
      expect(icon.red(x, y), greaterThan(icon.green(x, y)), reason: density);
      expect(icon.blue(x, y), greaterThan(icon.green(x, y)), reason: density);
    }
  });

  test('the adaptive icon has background, foreground and monochrome layers', () async {
    final xml = _read('$_res/mipmap-anydpi-v26/ic_launcher.xml');
    for (final layer in ['background', 'foreground', 'monochrome']) {
      expect(xml, contains('<$layer android:drawable="@mipmap/ic_launcher_$layer"'));
      for (final MapEntry(key: density, value: scale) in _densities.entries) {
        final image = await _png('$_res/mipmap-$density/ic_launcher_$layer.png');
        expect((image.width, image.height), ((108 * scale).round(), (108 * scale).round()),
            reason: '$layer $density');
      }
    }
  });

  test('launchers can mask the icon without cutting the drawing', () async {
    // Android keeps only a 66 dp circle of the 108 dp layer safe on every mask.
    const safe = 33 / 108;
    for (final layer in ['foreground', 'monochrome']) {
      final image = await _png('$_res/mipmap-xxxhdpi/ic_launcher_$layer.png');
      expect(image.reach, lessThanOrEqualTo(safe), reason: layer);
      expect(image.reach, greaterThan(safe * 0.85), reason: '$layer is too small');
      expect(image.alpha(0, 0), 0, reason: layer);
    }
    final background = await _png('$_res/mipmap-xxxhdpi/ic_launcher_background.png');
    expect(background.alpha(0, 0), 255);
  });

  test('there is a 512 px icon without transparency for the Play listing', () async {
    final file = File('docs/store/icon-512.png');
    expect(file.lengthSync(), lessThan(1024 * 1024));
    final icon = await _png(file.path);
    expect((icon.width, icon.height), (512, 512));
    for (var y = 0; y < 512; y++) {
      for (var x = 0; x < 512; x++) {
        if (icon.alpha(x, y) != 255) fail('transparent pixel at $x,$y');
      }
    }
  });

  test('the splash screen uses the icon colour', () {
    expect(_read('$_res/values/colors.xml'), contains('name="launch_background"'));
    for (final folder in ['drawable', 'drawable-v21']) {
      expect(_read('$_res/$folder/launch_background.xml'), contains('@color/launch_background'));
    }
    for (final folder in ['values-v31', 'values-night-v31']) {
      expect(_read('$_res/$folder/styles.xml'),
          contains('<item name="android:windowSplashScreenBackground">@color/launch_background</item>'));
    }
  });
}
