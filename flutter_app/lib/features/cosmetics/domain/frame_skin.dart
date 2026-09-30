enum FrameType {
  staticImage,
  premiumVideo,
}

class FrameOrnaments {
  final String? top;
  final String? bottom;
  final String? left;
  final String? right;

  const FrameOrnaments({
    this.top,
    this.bottom,
    this.left,
    this.right,
  });
}

class FrameSkin {
  final String id;
  final String name;
  final String framePath;
  final String? previewPath;
  final String? thumbnailPath;
  final FrameOrnaments? ornaments;
  final bool locked;
  final String rarity;
  final FrameType type;

  const FrameSkin({
    required this.id,
    required this.name,
    required this.framePath,
    this.previewPath,
    this.thumbnailPath,
    this.ornaments,
    this.locked = false,
    this.rarity = 'common',
    this.type = FrameType.staticImage,
  });

  /// Friendly name from a folder id.
  /// e.g. "crystal_reference_v2" -> "Crystal Reference V2"
  static String friendlyName(String id) {
    return id
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
