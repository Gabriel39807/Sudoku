import 'package:flutter/material.dart';
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/collections.dart';
import 'package:flutter_app/features/cosmetics/presentation/widgets/avatar_art.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_app/features/economy/domain/look_unlocks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every collection brings 25 pieces across every section', () {
    expect(Collections.all.length, greaterThanOrEqualTo(24));
    var total = 0;
    for (final collection in Collections.all) {
      final pieces = collection.pieces;
      expect(pieces.map((p) => p.kind).toSet(), LookKind.values.toSet(), reason: collection.name);
      expect(pieces, hasLength(25), reason: collection.name);
      total += pieces.length;
      for (final p in pieces) {
        expect(LookUnlocks.ids(p.kind), contains(p.id));
        expect(LookUnlocks.of(p.kind, p.id).free, isFalse, reason: p.id);
      }
    }
    expect(total, Collections.all.length * 25);
  });

  test('ids and names never repeat inside a section', () {
    for (final (ids, names) in [
      (AvatarCatalog.all.map((a) => a.id), AvatarCatalog.all.map((a) => a.name)),
      (AvatarFrameCatalog.all.map((a) => a.id), AvatarFrameCatalog.all.map((a) => a.name)),
      (GemFrameStyle.all.map((a) => a.id), GemFrameStyle.all.map((a) => a.name)),
      (BackgroundCatalog.all.map((a) => a.id), BackgroundCatalog.all.map((a) => a.name)),
      (GameBackgroundTheme.values.map((a) => a.id), GameBackgroundTheme.values.map((a) => a.label)),
      (List.generate(AppPalette.all.length, (i) => '$i'), AppPalette.all.map((p) => p.label)),
    ]) {
      expect(ids.toSet().length, ids.length);
      expect(names.toSet().length, names.length, reason: '${names.toList()..sort()}');
    }
  });

  testWidgets('every collection avatar has a drawing and paints', (tester) async {
    final avatars = AvatarCatalog.all.where((a) => a.id.startsWith('col_')).toList();
    expect(avatars, hasLength(collectionThemes.length * 10));
    expect(avatars.map((a) => a.accessory).toSet().length, greaterThanOrEqualTo(8));
    for (final avatar in avatars) {
      expect(hasAvatarArt(avatar.art ?? avatar.id), isTrue, reason: avatar.id);
    }
    for (final avatar in avatars.take(30)) {
      await tester.pumpWidget(MaterialApp(home: Center(child: AvatarArt(avatar: avatar, size: 80))));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: avatar.id);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
