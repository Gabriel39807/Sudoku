import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/chest.dart';
import 'kawaii_chest.dart';

/// The illustration of a chest among the [available] assets, or null when its
/// kind has none. An opened chest without its own picture keeps the closed one.
String? chestArtPath(ChestType type, {required bool opened, required Set<String> available}) {
  final closed = 'assets/chests/${type.name}.png';
  final open = 'assets/chests/${type.name}_open.png';
  if (opened && available.contains(open)) return open;
  return available.contains(closed) ? closed : null;
}

Set<String>? _files;

/// A chest of [type]: its illustration when there is one, otherwise the chest
/// drawn in code.
class ChestArt extends StatefulWidget {
  final ChestType type;
  final double size;
  final double open;
  final ChestMood mood;

  const ChestArt({
    super.key,
    required this.type,
    required this.size,
    this.open = 0,
    this.mood = ChestMood.awake,
  });

  @override
  State<ChestArt> createState() => _ChestArtState();
}

class _ChestArtState extends State<ChestArt> {
  @override
  void initState() {
    super.initState();
    if (_files == null) _load();
  }

  Future<void> _load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    _files = manifest.listAssets().where((a) => a.startsWith('assets/chests/')).toSet();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final path = chestArtPath(widget.type, opened: widget.open > 0, available: _files ?? const {});
    if (path != null) {
      return Image.asset(path, width: widget.size, height: widget.size, fit: BoxFit.contain);
    }
    return KawaiiChest(
      color: chestColorFor(widget.type),
      size: widget.size,
      open: widget.open,
      mood: widget.mood,
    );
  }
}
