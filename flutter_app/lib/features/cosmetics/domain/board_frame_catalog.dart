import 'package:flutter/painting.dart';

import '../../../shared/rarity.dart';
import '../presentation/widgets/scene_art.dart';
import 'collection_board_frames.dart';
import '../../../l10n/catalog/catalog.dart';

/// What decorates the band of a board frame.
enum BoardMotif {
  plain,
  stripes,
  pearls,
  scallop,
  rainbow,
  flowers,
  vines,
  laurel,
  clover,
  paws,
  butterflies,
  sakura,
  snow,
  waves,
  bubbles,
  ice,
  flames,
  lightning,
  aurora,
  comet,
  forged,
  bastion,
  candyland,
  soccer,
  race,
  panda,
  kittens,
  beehive,
  xmas,
  aquarium,
  train,
  lanterns,
  halloween,
  steampunk,
  slime,
  castle,
  solar,
  serpent,
  pharaoh,
  fireworks,
  stars,
  scales,
  runes,
  crown,
  hearts,
  pixel,
  notes,
  confetti,
  circuit,
}

/// Themes the collection can be filtered by.
enum BoardFrameGroup { crystal, colors, nature, elements, fantasy, fun }

/// The motifs that are whole animated scenes.
extension BoardMotifScene on BoardMotif {
  SceneKind? get scene => switch (this) {
        BoardMotif.flames => SceneKind.fire,
        BoardMotif.lightning => SceneKind.storm,
        BoardMotif.candyland => SceneKind.candyland,
        BoardMotif.soccer => SceneKind.soccer,
        BoardMotif.race => SceneKind.race,
        BoardMotif.panda => SceneKind.panda,
        BoardMotif.kittens => SceneKind.kittens,
        BoardMotif.beehive => SceneKind.beehive,
        BoardMotif.xmas => SceneKind.xmas,
        BoardMotif.aquarium => SceneKind.aquarium,
        BoardMotif.train => SceneKind.train,
        BoardMotif.lanterns => SceneKind.lanterns,
        BoardMotif.halloween => SceneKind.halloween,
        BoardMotif.steampunk => SceneKind.steampunk,
        BoardMotif.slime => SceneKind.slime,
        BoardMotif.castle => SceneKind.castle,
        BoardMotif.solar => SceneKind.solar,
        BoardMotif.serpent => SceneKind.serpent,
        BoardMotif.pharaoh => SceneKind.pharaoh,
        BoardMotif.fireworks => SceneKind.fireworks,
        _ => null,
      };
}

/// A board frame drawn in code, so it fits the grid exactly at any size.
class GemFrameStyle {
  final String id;
  final String _name;
  String get name => tr(_name);
  final Color light;
  final Color base;
  final Color dark;

  /// Colour behind the cells: deep enough for white digits.
  final Color well;
  final BoardMotif motif;
  final Rarity rarity;

  /// Whether the light and the decorations move.
  final bool moving;

  const GemFrameStyle(
      this.id, String name, this.light, this.base, this.dark, this.well, this.motif, this.rarity,
      {this.moving = false}) : _name = name;

  BoardFrameGroup get group => switch (motif) {
        BoardMotif.forged || BoardMotif.bastion => BoardFrameGroup.crystal,
        BoardMotif.plain ||
        BoardMotif.stripes ||
        BoardMotif.pearls ||
        BoardMotif.scallop ||
        BoardMotif.rainbow =>
          BoardFrameGroup.colors,
        BoardMotif.panda ||
        BoardMotif.beehive ||
        BoardMotif.aquarium ||
        BoardMotif.flowers ||
        BoardMotif.vines ||
        BoardMotif.laurel ||
        BoardMotif.clover ||
        BoardMotif.paws ||
        BoardMotif.butterflies ||
        BoardMotif.sakura =>
          BoardFrameGroup.nature,
        BoardMotif.solar ||
        BoardMotif.fireworks ||
        BoardMotif.snow ||
        BoardMotif.waves ||
        BoardMotif.bubbles ||
        BoardMotif.ice ||
        BoardMotif.flames ||
        BoardMotif.lightning ||
        BoardMotif.aurora ||
        BoardMotif.comet =>
          BoardFrameGroup.elements,
        BoardMotif.lanterns ||
        BoardMotif.halloween ||
        BoardMotif.steampunk ||
        BoardMotif.castle ||
        BoardMotif.serpent ||
        BoardMotif.pharaoh ||
        BoardMotif.stars ||
        BoardMotif.scales ||
        BoardMotif.runes ||
        BoardMotif.crown =>
          BoardFrameGroup.fantasy,
        BoardMotif.candyland ||
        BoardMotif.soccer ||
        BoardMotif.race ||
        BoardMotif.kittens ||
        BoardMotif.xmas ||
        BoardMotif.train ||
        BoardMotif.slime ||
        BoardMotif.hearts ||
        BoardMotif.pixel ||
        BoardMotif.notes ||
        BoardMotif.confetti ||
        BoardMotif.circuit =>
          BoardFrameGroup.fun,
      };

  /// Width of the frame, as a fraction of the board side.
  static const inset = 0.065;

  static const specials = <GemFrameStyle>[
    GemFrameStyle('sp_b_streak14', 'Fulgor Dorado', Color(0xFFFFF3B8), Color(0xFFFFC93C), Color(0xFF8A5A00), Color(0xFF3A2600),
        BoardMotif.laurel, Rarity.epic, moving: true),
    GemFrameStyle('sp_b_streak60', 'Sol Dorado', Color(0xFFFFEFA0), Color(0xFFFFB200), Color(0xFF8A5A00), Color(0xFF3D1F00),
        BoardMotif.scales, Rarity.legendary, moving: true),
    GemFrameStyle('sp_b_streak180', 'Corona Dorada', Color(0xFFFFFBE0), Color(0xFFFFD700), Color(0xFF8A5A00), Color(0xFF2A1B00),
        BoardMotif.crown, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_streak500', 'Eternidad Dorada', Color(0xFFFFFFFF), Color(0xFFFFE066), Color(0xFF8A5A00), Color(0xFF1F1400),
        BoardMotif.bastion, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_easy1000', 'Mil Calmas', Color(0xFFD9FFE4), Color(0xFF35D07F), Color(0xFF0E6B3A), Color(0xFF06281A),
        BoardMotif.laurel, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_inter500', 'Torbellino', Color(0xFFD2F0FF), Color(0xFF2FA8F0), Color(0xFF11508A), Color(0xFF071F3A),
        BoardMotif.hearts, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_hard300', 'Titán', Color(0xFFFFE0C2), Color(0xFFFF7A1F), Color(0xFF9A3200), Color(0xFF3A1000),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_expert200', 'Archimaestro', Color(0xFFEBD9FF), Color(0xFF9B5CFF), Color(0xFF47198F), Color(0xFF1C0840),
        BoardMotif.laurel, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_evil100', 'Señor del Abismo', Color(0xFFFFC9D2), Color(0xFFE8173F), Color(0xFF70001A), Color(0xFF250008),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_mythic50', 'Divinidad', Color(0xFFFFFFFF), Color(0xFFFFD84A), Color(0xFFB06A00), Color(0xFF3A2200),
        BoardMotif.laurel, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_wins1000', 'Mil Coronas', Color(0xFFFFE3F4), Color(0xFFFF4FB0), Color(0xFF8F105C), Color(0xFF33051F),
        BoardMotif.hearts, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_level50', 'Medio Camino', Color(0xFFD2FFFA), Color(0xFF1FD8C4), Color(0xFF05665C), Color(0xFF022520),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_level100', 'Centenario', Color(0xFFFFF1B0), Color(0xFFF2B705), Color(0xFF8A5A00), Color(0xFF322006),
        BoardMotif.laurel, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_level150', 'Eterno', Color(0xFFE9FDFF), Color(0xFF7FE3FF), Color(0xFF2F6FB0), Color(0xFF0C2340),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_streak7', 'Semana de Fuego', Color(0xFFFFD2A6), Color(0xFFFF6A1F), Color(0xFF8A2400), Color(0xFF35100A),
        BoardMotif.flames, Rarity.rare, moving: true),
    GemFrameStyle('sp_b_streak30', 'Mes Imparable', Color(0xFFFFC2E8), Color(0xFFE83E9C), Color(0xFF7A0E52), Color(0xFF31081F),
        BoardMotif.hearts, Rarity.epic, moving: true),
    GemFrameStyle('sp_b_streak100', 'Cien Días', Color(0xFFFFF1B0), Color(0xFFF2B705), Color(0xFF8A5A00), Color(0xFF322006),
        BoardMotif.laurel, Rarity.legendary, moving: true),
    GemFrameStyle('sp_b_streak365', 'Un Año Entero', Color(0xFFE9FDFF), Color(0xFF7FE3FF), Color(0xFF2F6FB0), Color(0xFF0C2340),
        BoardMotif.comet, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_easy100', 'Maestro Sereno', Color(0xFFD6FFD0), Color(0xFF5AD66F), Color(0xFF1B6E3A), Color(0xFF0A2A18),
        BoardMotif.clover, Rarity.epic, moving: true),
    GemFrameStyle('sp_b_inter100', 'Mente Ágil', Color(0xFFCDE4FF), Color(0xFF3E8BFF), Color(0xFF12388F), Color(0xFF0A1638),
        BoardMotif.lightning, Rarity.epic, moving: true),
    GemFrameStyle('sp_b_hard50', 'Corazón de Acero', Color(0xFFE6EBF5), Color(0xFF8F9BB8), Color(0xFF39415A), Color(0xFF161A28),
        BoardMotif.bastion, Rarity.legendary, moving: true),
    GemFrameStyle('sp_b_expert50', 'Gran Experto', Color(0xFFE8CCFF), Color(0xFF9B4DFF), Color(0xFF3E1285), Color(0xFF1B0A38),
        BoardMotif.runes, Rarity.legendary, moving: true),
    GemFrameStyle('sp_b_evil25', 'Domador del Mal', Color(0xFFFFB8B8), Color(0xFFD91E36), Color(0xFF5E0614), Color(0xFF22040A),
        BoardMotif.scales, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_mythic10', 'Leyenda Mítica', Color(0xFFFFE6FA), Color(0xFFD457FF), Color(0xFF3A0F6E), Color(0xFF17062E),
        BoardMotif.aurora, Rarity.mythic, moving: true),
    GemFrameStyle('sp_b_wins500', 'Quinientas Victorias', Color(0xFFC9FFF2), Color(0xFF12C4A8), Color(0xFF05605A), Color(0xFF052A28),
        BoardMotif.crown, Rarity.legendary, moving: true),
    GemFrameStyle('sp_b_perfect100', 'Perfección Pura', Color(0xFFFFFFFF), Color(0xFFFFD86B), Color(0xFF9A6BD0), Color(0xFF241640),
        BoardMotif.rainbow, Rarity.mythic, moving: true),
  ];

  static const all = <GemFrameStyle>[..._classics, ...collectionBoardFrames];

  static const _classics = <GemFrameStyle>[
    GemFrameStyle(
        'default', 'Clásico', Color(0xFFE2D6FF), Color(0xFF8B5CF6), Color(0xFF4C1D95), Color(0xFF241A57),
        BoardMotif.plain, Rarity.common),
    GemFrameStyle(
        'board_silver', 'Plata', Color(0xFFFFFFFF), Color(0xFFB8C2D6), Color(0xFF5E6880), Color(0xFF232A42),
        BoardMotif.plain, Rarity.common, moving: false),
    GemFrameStyle(
        'board_gold', 'Oro', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.plain, Rarity.common, moving: false),
    GemFrameStyle(
        'board_rose', 'Rosa Chicle', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.plain, Rarity.common, moving: false),
    GemFrameStyle(
        'board_ocean', 'Océano', Color(0xFFC8FFF0), Color(0xFF1EC9A8), Color(0xFF0B6B66), Color(0xFF0A3238),
        BoardMotif.plain, Rarity.common, moving: false),
    GemFrameStyle(
        'board_night', 'Medianoche', Color(0xFFAEB4D0), Color(0xFF3A3F5C), Color(0xFF12141F), Color(0xFF161A30),
        BoardMotif.plain, Rarity.common, moving: false),
    GemFrameStyle(
        'board_sailor', 'Marinero', Color(0xFFA8C0FF), Color(0xFF2E4FD0), Color(0xFF12205E), Color(0xFF0B1238),
        BoardMotif.stripes, Rarity.common, moving: false),
    GemFrameStyle(
        'board_caramel', 'Caramelo', Color(0xFFFFFFFF), Color(0xFFFF5DA2), Color(0xFFA8175A), Color(0xFF4A1840),
        BoardMotif.stripes, Rarity.common, moving: false),
    GemFrameStyle(
        'board_bee', 'Abejita', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.stripes, Rarity.common, moving: false),
    GemFrameStyle(
        'board_pearls', 'Perlas', Color(0xFFFFFFFF), Color(0xFFB8C2D6), Color(0xFF5E6880), Color(0xFF232A42),
        BoardMotif.pearls, Rarity.common, moving: false),
    GemFrameStyle(
        'board_gumballs', 'Bolitas Dulces', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.pearls, Rarity.common, moving: false),
    GemFrameStyle(
        'board_cookie', 'Galleta', Color(0xFFF5D7A8), Color(0xFFB5763F), Color(0xFF5E3518), Color(0xFF2E1A10),
        BoardMotif.scallop, Rarity.common, moving: false),
    GemFrameStyle(
        'board_lace', 'Encaje', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.scallop, Rarity.common, moving: false),
    GemFrameStyle(
        'board_pixel', 'Píxel', Color(0xFFD6FFB8), Color(0xFF4CD137), Color(0xFF1B6B23), Color(0xFF0F3A2C),
        BoardMotif.pixel, Rarity.common, moving: false),
    GemFrameStyle(
        'board_garden', 'Jardín', Color(0xFFC8F0A0), Color(0xFF4E9E3F), Color(0xFF1F4F22), Color(0xFF12291A),
        BoardMotif.flowers, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_spring', 'Primavera', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.flowers, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_vines', 'Enredadera', Color(0xFFC8F0A0), Color(0xFF4E9E3F), Color(0xFF1F4F22), Color(0xFF12291A),
        BoardMotif.vines, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_autumn', 'Otoño', Color(0xFFFFE3A3), Color(0xFFFF9F1C), Color(0xFFB4530A), Color(0xFF45200F),
        BoardMotif.vines, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_laurel', 'Laurel Dorado', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.laurel, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_clover', 'Trébol', Color(0xFFD6FFB8), Color(0xFF4CD137), Color(0xFF1B6B23), Color(0xFF0F3A2C),
        BoardMotif.clover, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_paws', 'Huellitas', Color(0xFFF5D7A8), Color(0xFFB5763F), Color(0xFF5E3518), Color(0xFF2E1A10),
        BoardMotif.paws, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_hearts', 'Corazones', Color(0xFFFFC2CF), Color(0xFFFF3B6B), Color(0xFF9B0F3D), Color(0xFF47102B),
        BoardMotif.hearts, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_stars', 'Estrellado', Color(0xFFA8C0FF), Color(0xFF2E4FD0), Color(0xFF12205E), Color(0xFF0B1238),
        BoardMotif.stars, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_snowflake', 'Copos', Color(0xFFFFFFFF), Color(0xFFBFE6FF), Color(0xFF4F8FC4), Color(0xFF163352),
        BoardMotif.snow, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_music', 'Melodía', Color(0xFFF2C6FF), Color(0xFFC04CFD), Color(0xFF5B1296), Color(0xFF2A0F4A),
        BoardMotif.notes, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_party', 'Cumpleaños', Color(0xFFD9C9FF), Color(0xFF8B5CF6), Color(0xFF4C1D95), Color(0xFF241A57),
        BoardMotif.confetti, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_circuit', 'Circuito', Color(0xFFC8FFF0), Color(0xFF1EC9A8), Color(0xFF0B6B66), Color(0xFF0A3238),
        BoardMotif.circuit, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_scales', 'Escamas', Color(0xFFC8FFF0), Color(0xFF1EC9A8), Color(0xFF0B6B66), Color(0xFF0A3238),
        BoardMotif.scales, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_butterflies', 'Mariposas', Color(0xFFF2C6FF), Color(0xFFC04CFD), Color(0xFF5B1296), Color(0xFF2A0F4A),
        BoardMotif.butterflies, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_bloom', 'Jardín al Viento', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.flowers, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_love', 'Latidos', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.hearts, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_blizzard', 'Ventisca', Color(0xFFE0F8FF), Color(0xFF35C8FF), Color(0xFF0A5A94), Color(0xFF0D2C52),
        BoardMotif.snow, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_tide', 'Marea Viva', Color(0xFFBDEBFF), Color(0xFF1EA7FD), Color(0xFF0B4F9C), Color(0xFF0F2557),
        BoardMotif.waves, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_soda', 'Burbujas', Color(0xFFC8FFF0), Color(0xFF1EC9A8), Color(0xFF0B6B66), Color(0xFF0A3238),
        BoardMotif.bubbles, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_glacier', 'Glaciar', Color(0xFFFFFFFF), Color(0xFFBFE6FF), Color(0xFF4F8FC4), Color(0xFF163352),
        BoardMotif.ice, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_concert', 'Concierto', Color(0xFFA8C0FF), Color(0xFF2E4FD0), Color(0xFF12205E), Color(0xFF0B1238),
        BoardMotif.notes, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_arcade', 'Arcade', Color(0xFFF2C6FF), Color(0xFFC04CFD), Color(0xFF5B1296), Color(0xFF2A0F4A),
        BoardMotif.pixel, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_matrix', 'Matriz', Color(0xFFEFFFC2), Color(0xFF8BE000), Color(0xFF3B6B00), Color(0xFF1C3310),
        BoardMotif.circuit, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_galaxy', 'Galaxia', Color(0xFFF0D6FF), Color(0xFFA855F7), Color(0xFF4A148C), Color(0xFF1F0F45),
        BoardMotif.stars, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_fiesta', 'Fiesta', Color(0xFFFFFFFF), Color(0xFFFF5DA2), Color(0xFFA8175A), Color(0xFF4A1840),
        BoardMotif.confetti, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_wildfire', 'Fuego Vivo', Color(0xFFFFD2B0), Color(0xFFFF5A36), Color(0xFF9E1B0B), Color(0xFF3F120C),
        BoardMotif.flames, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_storm', 'Tormenta de Rayos', Color(0xFFA8C0FF), Color(0xFF2E4FD0), Color(0xFF12205E), Color(0xFF0B1238),
        BoardMotif.lightning, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_sakura', 'Torbellino Sakura', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.sakura, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_aurora', 'Aurora Boreal', Color(0xFFC8FFF0), Color(0xFF1EC9A8), Color(0xFF0B6B66), Color(0xFF0A3238),
        BoardMotif.aurora, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_comet', 'Cometa', Color(0xFFA8C0FF), Color(0xFF2E4FD0), Color(0xFF12205E), Color(0xFF0B1238),
        BoardMotif.comet, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_runes', 'Runas Antiguas', Color(0xFFAEB4D0), Color(0xFF3A3F5C), Color(0xFF12141F), Color(0xFF161A30),
        BoardMotif.runes, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_dragon', 'Escamas de Dragón', Color(0xFFFFC2CF), Color(0xFFFF3B6B), Color(0xFF9B0F3D), Color(0xFF47102B),
        BoardMotif.scales, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_rainbow', 'Arcoíris', Color(0xFFD9C9FF), Color(0xFF8B5CF6), Color(0xFF4C1D95), Color(0xFF241A57),
        BoardMotif.rainbow, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_bluefire', 'Fuego Azul', Color(0xFFBDEBFF), Color(0xFF1EA7FD), Color(0xFF0B4F9C), Color(0xFF0F2557),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_holyfire', 'Fuego Sagrado', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_redstorm', 'Rayo Carmesí', Color(0xFFFFC2CF), Color(0xFFFF3B6B), Color(0xFF9B0F3D), Color(0xFF47102B),
        BoardMotif.lightning, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_nebula', 'Nebulosa', Color(0xFFF0D6FF), Color(0xFFA855F7), Color(0xFF4A148C), Color(0xFF1F0F45),
        BoardMotif.aurora, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_arcane', 'Círculo Arcano', Color(0xFFF2C6FF), Color(0xFFC04CFD), Color(0xFF5B1296), Color(0xFF2A0F4A),
        BoardMotif.runes, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_meteor', 'Lluvia de Meteoros', Color(0xFFFFD2B0), Color(0xFFFF5A36), Color(0xFF9E1B0B), Color(0xFF3F120C),
        BoardMotif.comet, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_prism', 'Prisma Celestial', Color(0xFFFFFFFF), Color(0xFFBFE6FF), Color(0xFF4F8FC4), Color(0xFF163352),
        BoardMotif.rainbow, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_emperor', 'Emperador', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.crown, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_empress', 'Emperatriz', Color(0xFFFFFFFF), Color(0xFFFF5DA2), Color(0xFFA8175A), Color(0xFF4A1840),
        BoardMotif.crown, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_grape', 'Uva', Color(0xFFD9C9FF), Color(0xFF8B5CF6), Color(0xFF4C1D95), Color(0xFF241A57),
        BoardMotif.plain, Rarity.common, moving: false),
    GemFrameStyle(
        'board_mint', 'Menta', Color(0xFFC8FFF0), Color(0xFF1EC9A8), Color(0xFF0B6B66), Color(0xFF0A3238),
        BoardMotif.stripes, Rarity.common, moving: false),
    GemFrameStyle(
        'board_lemonade', 'Limonada', Color(0xFFEFFFC2), Color(0xFF8BE000), Color(0xFF3B6B00), Color(0xFF1C3310),
        BoardMotif.scallop, Rarity.common, moving: false),
    GemFrameStyle(
        'board_marbles', 'Canicas', Color(0xFFE0F8FF), Color(0xFF35C8FF), Color(0xFF0A5A94), Color(0xFF0D2C52),
        BoardMotif.pearls, Rarity.common, moving: false),
    GemFrameStyle(
        'board_koi', 'Estanque Koi', Color(0xFFFFE3A3), Color(0xFFFF9F1C), Color(0xFFB4530A), Color(0xFF45200F),
        BoardMotif.scales, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_kitten', 'Gatitos', Color(0xFFFFE0F0), Color(0xFFFF6FB0), Color(0xFFB0286A), Color(0xFF45123A),
        BoardMotif.paws, Rarity.rare, moving: false),
    GemFrameStyle(
        'board_lucky', 'Buena Suerte', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.clover, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_olive', 'Olivo Eterno', Color(0xFFD6FFB8), Color(0xFF4CD137), Color(0xFF1B6B23), Color(0xFF0F3A2C),
        BoardMotif.laurel, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_jungle', 'Selva Viva', Color(0xFFEFFFC2), Color(0xFF8BE000), Color(0xFF3B6B00), Color(0xFF1C3310),
        BoardMotif.vines, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_toxic', 'Fuego Tóxico', Color(0xFFEFFFC2), Color(0xFF8BE000), Color(0xFF3B6B00), Color(0xFF1C3310),
        BoardMotif.flames, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_darkfire', 'Fuego Oscuro', Color(0xFFAEB4D0), Color(0xFF3A3F5C), Color(0xFF12141F), Color(0xFF161A30),
        BoardMotif.flames, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_thunder_gold', 'Trueno Dorado', Color(0xFFFFF0B3), Color(0xFFFFB300), Color(0xFFA85200), Color(0xFF3D1F08),
        BoardMotif.lightning, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_abyss', 'Abismo Marino', Color(0xFFA8C0FF), Color(0xFF2E4FD0), Color(0xFF12205E), Color(0xFF0B1238),
        BoardMotif.bubbles, Rarity.legendary, moving: true),
    GemFrameStyle(
        'crystal_ruby', 'Cristal de Rubí', Color(0xFFFF9AA8), Color(0xFFE0213F), Color(0xFF6E0718), Color(0xFF2A0C14),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_amethyst', 'Cristal de Amatista', Color(0xFFE7C2FF), Color(0xFF9B4DFF), Color(0xFF3F1185), Color(0xFF1C0C33),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_sapphire', 'Cristal de Zafiro', Color(0xFFB5D8FF), Color(0xFF2F7BFF), Color(0xFF0B2F8F), Color(0xFF0A1535),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_emerald', 'Cristal de Esmeralda', Color(0xFFC2FFDA), Color(0xFF16C172), Color(0xFF05603A), Color(0xFF07241A),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_amber', 'Cristal de Ámbar', Color(0xFFFFE9A8), Color(0xFFFFA514), Color(0xFF8F4300), Color(0xFF2B1706),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_aqua', 'Cristal de Aguamarina', Color(0xFFD4FBFF), Color(0xFF2ED3E6), Color(0xFF08707F), Color(0xFF062830),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_rose', 'Cuarzo Rosa', Color(0xFFFFD9EC), Color(0xFFFF5CA8), Color(0xFF8E1457), Color(0xFF2C0A1E),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_onyx', 'Cristal de Ónix', Color(0xFFC9CDDA), Color(0xFF565C75), Color(0xFF14161F), Color(0xFF0E0F18),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_diamond', 'Cristal de Diamante', Color(0xFFFFFFFF), Color(0xFFBFE9FF), Color(0xFF4B83B5), Color(0xFF12233A),
        BoardMotif.forged, Rarity.rare, moving: false),
    GemFrameStyle(
        'crystal_ruby_live', 'Rubí Palpitante', Color(0xFFFF9AA8), Color(0xFFE0213F), Color(0xFF6E0718), Color(0xFF2A0C14),
        BoardMotif.forged, Rarity.epic, moving: true),
    GemFrameStyle(
        'crystal_sapphire_live', 'Zafiro Palpitante', Color(0xFFB5D8FF), Color(0xFF2F7BFF), Color(0xFF0B2F8F), Color(0xFF0A1535),
        BoardMotif.forged, Rarity.epic, moving: true),
    GemFrameStyle(
        'crystal_amethyst_live', 'Amatista Palpitante', Color(0xFFE7C2FF), Color(0xFF9B4DFF), Color(0xFF3F1185), Color(0xFF1C0C33),
        BoardMotif.forged, Rarity.epic, moving: true),
    GemFrameStyle(
        'crystal_ruby_lord', 'Señor del Rubí', Color(0xFFFF9AA8), Color(0xFFE0213F), Color(0xFF6E0718), Color(0xFF2A0C14),
        BoardMotif.bastion, Rarity.legendary, moving: true),
    GemFrameStyle(
        'crystal_amethyst_queen', 'Reina Amatista', Color(0xFFE7C2FF), Color(0xFF9B4DFF), Color(0xFF3F1185), Color(0xFF1C0C33),
        BoardMotif.bastion, Rarity.legendary, moving: true),
    GemFrameStyle(
        'crystal_sapphire_titan', 'Titán de Zafiro', Color(0xFFB5D8FF), Color(0xFF2F7BFF), Color(0xFF0B2F8F), Color(0xFF0A1535),
        BoardMotif.bastion, Rarity.legendary, moving: true),
    GemFrameStyle(
        'crystal_emerald_guard', 'Guardián Esmeralda', Color(0xFFC2FFDA), Color(0xFF16C172), Color(0xFF05603A), Color(0xFF07241A),
        BoardMotif.bastion, Rarity.legendary, moving: true),
    GemFrameStyle(
        'crystal_diamond_throne', 'Trono de Diamante', Color(0xFFFFFFFF), Color(0xFFBFE9FF), Color(0xFF4B83B5), Color(0xFF12233A),
        BoardMotif.bastion, Rarity.mythic, moving: true),
    GemFrameStyle(
        'crystal_amber_heart', 'Corazón de Ámbar', Color(0xFFFFE9A8), Color(0xFFFFA514), Color(0xFF8F4300), Color(0xFF2B1706),
        BoardMotif.bastion, Rarity.mythic, moving: true),
    GemFrameStyle(
        'crystal_onyx_eclipse', 'Eclipse de Ónix', Color(0xFFC9CDDA), Color(0xFF565C75), Color(0xFF14161F), Color(0xFF0E0F18),
        BoardMotif.bastion, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_candyland', 'Mundo Dulce', Color(0xFFFFCBE1), Color(0xFFFF7FB6), Color(0xFF7F3F5B), Color(0xFF321924),
        BoardMotif.candyland, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_soccer', 'Gran Gol', Color(0xFFB3E2BD), Color(0xFF43B85A), Color(0xFF215C2D), Color(0xFF0D2411),
        BoardMotif.soccer, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_race', 'Autopista', Color(0xFFFFB0B8), Color(0xFFFF3B4E), Color(0xFF7F1D27), Color(0xFF320B0F),
        BoardMotif.race, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_panda', 'Pandas del Bambú', Color(0xFFD1EAB6), Color(0xFF8CCB4A), Color(0xFF466525), Color(0xFF1B280E),
        BoardMotif.panda, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_kittens', 'Michis Curiosos', Color(0xFFE3D0F9), Color(0xFFB98AF0), Color(0xFF5C4578), Color(0xFF241B2F),
        BoardMotif.kittens, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_beehive', 'La Colmena', Color(0xFFFFE2A5), Color(0xFFFFB81F), Color(0xFF7F5C0F), Color(0xFF322406),
        BoardMotif.beehive, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_xmas', 'Luces de Navidad', Color(0xFFABD4BB), Color(0xFF2F9455), Color(0xFF174A2A), Color(0xFF091D10),
        BoardMotif.xmas, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_aquarium', 'Acuario', Color(0xFFA5DBFE), Color(0xFF1EA7FD), Color(0xFF0F537E), Color(0xFF052132),
        BoardMotif.aquarium, Rarity.epic, moving: true),
    GemFrameStyle(
        'board_train', 'Expreso Mágico', Color(0xFFF5ADB2), Color(0xFFE8333F), Color(0xFF74191F), Color(0xFF2E0A0C),
        BoardMotif.train, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_lanterns', 'Faroles de la Fortuna', Color(0xFFF5ADB2), Color(0xFFE8333F), Color(0xFF74191F), Color(0xFF2E0A0C),
        BoardMotif.lanterns, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_spooky', 'Calabazas Encantadas', Color(0xFFFFC9A1), Color(0xFFFF7A14), Color(0xFF7F3D0A), Color(0xFF321803),
        BoardMotif.halloween, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_steampunk', 'El Relojero', Color(0xFFEFDBBD), Color(0xFFD9A55A), Color(0xFF6C522D), Color(0xFF2B2011),
        BoardMotif.steampunk, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_slime', 'Baba Traviesa', Color(0xFFCAF2AA), Color(0xFF7CE02B), Color(0xFF3E7015), Color(0xFF182C08),
        BoardMotif.slime, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_castle', 'Castillo de Antorchas', Color(0xFFD1D3DC), Color(0xFF8C93A8), Color(0xFF464954), Color(0xFF1B1D21),
        BoardMotif.castle, Rarity.legendary, moving: true),
    GemFrameStyle(
        'board_solar', 'Sistema Solar', Color(0xFFFFE6A5), Color(0xFFFFC21F), Color(0xFF7F610F), Color(0xFF322606),
        BoardMotif.solar, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_serpent', 'Dragón de la Perla', Color(0xFFA1DCC1), Color(0xFF14A866), Color(0xFF0A5433), Color(0xFF032114),
        BoardMotif.serpent, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_pharaoh', 'Tesoro del Faraón', Color(0xFFFFE6B1), Color(0xFFFFC23D), Color(0xFF7F611E), Color(0xFF32260C),
        BoardMotif.pharaoh, Rarity.mythic, moving: true),
    GemFrameStyle(
        'board_fireworks', 'Fuegos Artificiales', Color(0xFFFFB7D1), Color(0xFFFF4D8D), Color(0xFF7F2646), Color(0xFF320F1C),
        BoardMotif.fireworks, Rarity.mythic, moving: true),
  ];

  /// The style of a frame id, or null when that frame is an image.
  static GemFrameStyle? of(String frameId) {
    for (final style in [...all, ...specials]) {
      if (style.id == frameId) return style;
    }
    return null;
  }
}
