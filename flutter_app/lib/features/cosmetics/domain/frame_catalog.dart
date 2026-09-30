import 'dart:convert';
import 'package:flutter/services.dart';
import 'frame_skin.dart';

class FrameCatalog {
  FrameCatalog._();

  static List<FrameSkin>? _cached;

  static FrameSkin get fallbackDefault => FrameSkin(
    id: 'default',
    name: 'Default',
    framePath: 'assets/cosmetics/board_frames/common/default/frame.webp',
  );

  static Future<List<FrameSkin>> loadAll() async {
    if (_cached != null) return _cached!;

    AssetManifest manifest;
    try {
      manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    } catch (_) {
      _cached = [fallbackDefault];
      return _cached!;
    }

    final entries = manifest.listAssets().toSet();
    final frames = <String, FrameSkin>{};

    // 1. Premium MP4 first (take priority)
    for (final path in entries) {
      if (path.endsWith('/frame.mp4') && path.startsWith('assets/cosmetics/premium_frames/')) {
        _addPremiumFrame(frames, path, entries, isVideo: true);
      }
    }

    // 2. Board frames (staticImage)
    for (final path in entries) {
      if (path.endsWith('/frame.webp')) {
        if (path.startsWith('assets/cosmetics/board_frames/')) {
          _addBoardFrame(frames, path);
        }
      }
    }

    // 3. Premium WEBP only if no MP4 exists
    for (final path in entries) {
      if (path.endsWith('/frame.webp') && path.startsWith('assets/cosmetics/premium_frames/')) {
        _addPremiumFrame(frames, path, entries, isVideo: false);
      }
    }

    _cached = frames.values.toList();
    return _cached!;
  }

  static void invalidateCache() => _cached = null;

  /// Normalize a folder name to a clean lowercase_underscore ID.
  /// "Felfire Sovereign" -> "felfire_sovereign"
  /// "Electric_blue"     -> "electric_blue"
  static String _normalizeId(String raw) {
    return raw
        .toLowerCase()
        .replaceAll(' ', '_');
  }

  static String _friendlyName(String id) {
    return id
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static void _addBoardFrame(Map<String, FrameSkin> frames, String path) {
    final parts = path.split('/');
    if (parts.length < 6) return;
    final rarity = parts[3];
    final rawId = parts[4];
    final id = _normalizeId(rawId);
    if (frames.containsKey(id)) return;

    frames[id] = FrameSkin(
      id: id,
      name: _friendlyName(id),
      rarity: rarity == 'uncommon' ? 'uncommon' : rarity,
      framePath: path,
    );
  }

  static void _addPremiumFrame(
    Map<String, FrameSkin> frames,
    String path,
    Set<String> entries, {
    required bool isVideo,
  }) {
    final parts = path.split('/');
    if (parts.length < 4) return;
    final rawId = parts[3];
    final id = _normalizeId(rawId);
    if (frames.containsKey(id)) return;

    final base = 'assets/cosmetics/premium_frames/$rawId';
    String? previewPath;
    for (final candidate in ['$base/preview.webp', '$base/preview.png', '$base/thumbnail.webp', '$base/thumbnail.png']) {
      if (entries.contains(candidate)) {
        previewPath = candidate;
        break;
      }
    }

    frames[id] = FrameSkin(
      id: id,
      name: _friendlyName(id),
      rarity: 'legendary',
      framePath: path,
      previewPath: previewPath,
      type: isVideo ? FrameType.premiumVideo : FrameType.staticImage,
    );
  }

  static String displayPath(FrameSkin frame) {
    return frame.previewPath ?? frame.framePath;
  }
}
