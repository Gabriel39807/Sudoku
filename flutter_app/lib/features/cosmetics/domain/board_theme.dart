import 'package:flutter/material.dart';
import '../../../l10n/catalog/catalog.dart';

class BoardTheme {
  final String id;
  final String _name;
  String get name => tr(_name);
  final String backgroundPath;
  final String frameId;
  final bool locked;
  final String rarity;

  const BoardTheme({
    required this.id,
    required String name,
    required this.backgroundPath,
    required this.frameId,
    this.locked = false,
    this.rarity = 'common',
  }) : _name = name;

  ImageProvider get imageProvider => AssetImage(backgroundPath);

  BoardTheme copyWith({
    String? id,
    String? name,
    String? backgroundPath,
    String? frameId,
    bool? locked,
    String? rarity,
  }) {
    return BoardTheme(
      id: id ?? this.id,
      name: name ?? _name,
      backgroundPath: backgroundPath ?? this.backgroundPath,
      frameId: frameId ?? this.frameId,
      locked: locked ?? this.locked,
      rarity: rarity ?? this.rarity,
    );
  }

  static final List<BoardTheme> defaults = [
    BoardTheme(
      id: 'default',
      name: 'Default',
      backgroundPath: 'assets/cosmetics/backgrounds/common/mist_violet.webp',
      frameId: 'default',
      rarity: 'common',
    ),
    BoardTheme(
      id: 'night',
      name: 'Night',
      backgroundPath: 'assets/cosmetics/backgrounds/common/starfield.webp',
      frameId: 'shadow',
      rarity: 'uncommon',
    ),
    BoardTheme(
      id: 'crystal',
      name: 'Crystal',
      backgroundPath: 'assets/cosmetics/backgrounds/common/mist_blue.webp',
      frameId: 'crystal',
      rarity: 'rare',
    ),
  ];
}
