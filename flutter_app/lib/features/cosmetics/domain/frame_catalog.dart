import 'board_frame_catalog.dart';
import 'frame_skin.dart';

/// The board frames, all of them drawn in code.
class FrameCatalog {
  FrameCatalog._();

  static List<FrameSkin>? _cached;

  static FrameSkin get fallbackDefault => _skin(GemFrameStyle.all.first);

  static Future<List<FrameSkin>> loadAll() async => _cached ??= [for (final style in [...GemFrameStyle.all, ...GemFrameStyle.specials]) _skin(style)];

  static void invalidateCache() => _cached = null;

  static FrameSkin _skin(GemFrameStyle style) =>
      FrameSkin(id: style.id, name: style.name, rarity: style.rarity.name, framePath: '');
}
