import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/shared/rarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nothing common moves: movement is what makes a piece special', () {
    final wrong = [
      for (final b in BackgroundCatalog.all)
        if (b.rarity == Rarity.common && b.motion != null) b.id,
      for (final f in GemFrameStyle.all)
        if (f.rarity == Rarity.common && f.moving) f.id,
      for (final f in AvatarFrameCatalog.all)
        if (f.rarity == Rarity.common && f.isAnimated) f.id,
      for (final a in AvatarCatalog.all)
        if (a.rarity == Rarity.common && a.isAnimated) a.id,
    ];
    expect(wrong, isEmpty);
  });
}
