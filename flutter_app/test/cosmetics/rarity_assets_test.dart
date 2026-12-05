import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/background_cosmetic.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

/// Asset paths are built from the rarity, so changing the enum must not move
/// any of them.
void main() {
  group('Background catalog', () {
    test('every background points to an existing file in its rarity folder', () {
      for (final bg in BackgroundCatalog.all) {
        expect(bg.assetPath, startsWith('assets/cosmetics/backgrounds/${bg.rarity.name}/'),
            reason: bg.id);
        expect(File(bg.assetPath).existsSync(), isTrue, reason: '${bg.id}: ${bg.assetPath}');
      }
    });

    test('known asset paths stay identical', () {
      String pathOf(String id) => BackgroundCatalog.byId(id)!.assetPath;
      expect(pathOf('ember_forge'), 'assets/cosmetics/backgrounds/common/ember_forge.webp');
      expect(pathOf('obsidian_flare'), 'assets/cosmetics/backgrounds/rare/obsidian_flare.webp');
      expect(pathOf('shadow_glass'), 'assets/cosmetics/backgrounds/epic/shadow_glass.webp');
      expect(pathOf('pagoda'), 'assets/cosmetics/backgrounds/legendary/pagoda.webp');
    });

    test('default background path is unchanged', () {
      expect(BackgroundCatalog.defaultAssetPath,
          'assets/cosmetics/backgrounds/common/mist_violet.webp');
    });

    test('a background can be mythic', () {
      const bg = BackgroundCosmetic(
        id: 'x',
        name: 'X',
        assetPath: 'p',
        unlockLevel: 100,
        rarity: Rarity.mythic,
      );
      expect(bg.rarity.label, 'MÍTICO');
    });

    test('backgrounds accept the shared Rarity type', () {
      for (final bg in BackgroundCatalog.all) {
        expect(bg.rarity, isA<Rarity>());
      }
    });
  });

  group('Avatar and frame asset paths', () {
    test('avatar asset path uses the rarity asset directory', () {
      const avatar = AvatarDef(
        id: 'test_avatar',
        name: 'T',
        gemCost: 1,
        rarity: Rarity.mythic,
        source: AvatarSource.asset,
        color1: Color(0xFF000000),
        color2: Color(0xFF000000),
        description: '',
      );
      expect(avatar.displayAssetPath, 'assets/cosmetics/avatars/premium/test_avatar.webp');
    });

    test('frame asset path uses the rarity asset directory', () {
      const frame = AvatarFrameDef(
        id: 'test_frame',
        name: 'T',
        gemCost: 1,
        rarity: Rarity.legendary,
        source: AvatarFrameSource.asset,
      );
      expect(frame.displayAssetPath, 'assets/cosmetics/avatar_frames/legendary/test_frame.webp');
    });

    test('mythic and legendary avatars and frames are animated', () {
      for (final a in AvatarCatalog.all) {
        expect(a.isAnimated, a.rarity == Rarity.mythic || a.rarity == Rarity.legendary,
            reason: a.id);
      }
      for (final f in AvatarFrameCatalog.all) {
        // Frames of lower rarities may move too; the exclusive ones always do.
        if (f.rarity == Rarity.mythic || f.rarity == Rarity.legendary) {
          expect(f.isAnimated, isTrue, reason: f.id);
        }
      }
    });
  });
}
