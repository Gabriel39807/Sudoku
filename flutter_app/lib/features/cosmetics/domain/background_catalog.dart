import '../../../shared/rarity.dart';
import 'background_cosmetic.dart';
import 'collection_backgrounds.dart';
import '../../../l10n/catalog/catalog.dart';

class BackgroundCatalog {
  BackgroundCatalog._();

  static final List<BackgroundCosmetic> all = _buildCatalog([
    ..._entries,
    for (final c in collectionBackgrounds) _BackgroundEntry(c.id, c.name, c.level, c.rarity, c.motion),
  ]);

  /// Earned by feats only, outside [all].
  static final List<BackgroundCosmetic> specials = _buildCatalog(_specialEntries);

  static BackgroundCosmetic? byId(String id) {
    try {
      return [...all, ...specials].firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  static String get defaultAssetPath => 'assets/cosmetics/backgrounds/common/mist_violet.webp';

  static bool hasAssetPath(String path) {
    return all.any((b) => b.assetPath == path);
  }

  /// Map of old IDs (bg_01…bg_11) to new IDs for migration.
  static String migrateId(String oldId) {
    const map = {
      'bg_01': 'ember_forge',
      'bg_02': 'lava_core',
      'bg_03': 'obsidian_flare',
      'bg_04': 'crimson_rift',
      'bg_05': 'shadow_glass',
      'bg_06': 'void_ember',
      'bg_07': 'infernal_crystal',
      'bg_08': 'molten_depths',
      'bg_09': 'abyss_core',
      'bg_10': 'shadow_veil',
      'bg_11': 'pagoda',
      // The tutorial used to give a background that never existed.
      'celestial_horizon': 'lighthouse',
    };
    return map[oldId] ?? oldId;
  }

  /// The common ones are free. The rest are earned by level, not sold (spec 5.5): rare at 4 and 8,
  /// epic at 12, 18 and 25, legendary at 35, 50, 65 and 80. There is no mythic
  /// background yet.
  static const List<_BackgroundEntry> _specialEntries = [
    _BackgroundEntry('sp_g_streak14', 'Fulgor Dorado', null, Rarity.epic, BackgroundMotion.twinkle),
    _BackgroundEntry('sp_g_streak60', 'Sol Dorado', null, Rarity.legendary, BackgroundMotion.twinkle),
    _BackgroundEntry('sp_g_streak180', 'Corona Dorada', null, Rarity.mythic, BackgroundMotion.glow),
    _BackgroundEntry('sp_g_streak500', 'Eternidad Dorada', null, Rarity.mythic, BackgroundMotion.glow),
    _BackgroundEntry('sp_g_streak7', 'Semana de Fuego', null, Rarity.rare, BackgroundMotion.embers),
    _BackgroundEntry('sp_g_streak30', 'Mes Imparable', null, Rarity.epic, BackgroundMotion.petals),
    _BackgroundEntry('sp_g_streak100', 'Cien Días', null, Rarity.legendary, BackgroundMotion.glow),
    _BackgroundEntry('sp_g_streak365', 'Un Año Entero', null, Rarity.mythic, BackgroundMotion.snow),
    _BackgroundEntry('sp_g_easy100', 'Maestro Sereno', null, Rarity.epic, BackgroundMotion.fireflies),
    _BackgroundEntry('sp_g_inter100', 'Mente Ágil', null, Rarity.epic, BackgroundMotion.comets),
    _BackgroundEntry('sp_g_hard50', 'Corazón de Acero', null, Rarity.legendary, BackgroundMotion.rain),
    _BackgroundEntry('sp_g_expert50', 'Gran Experto', null, Rarity.legendary, BackgroundMotion.twinkle),
    _BackgroundEntry('sp_g_evil25', 'Domador del Mal', null, Rarity.mythic, BackgroundMotion.embers),
    _BackgroundEntry('sp_g_mythic10', 'Leyenda Mítica', null, Rarity.mythic, BackgroundMotion.glow),
    _BackgroundEntry('sp_g_wins500', 'Quinientas Victorias', null, Rarity.legendary, BackgroundMotion.bubbles),
    _BackgroundEntry('sp_g_perfect100', 'Perfección Pura', null, Rarity.mythic, BackgroundMotion.twinkle),
  ];

  static const List<_BackgroundEntry> _entries = [
    _BackgroundEntry('classic', 'Clásico', null, Rarity.common),
    _BackgroundEntry('ember_forge', 'Brasas', null, Rarity.common),
    _BackgroundEntry('lava_core', 'Grietas de Lava', null, Rarity.common),
    _BackgroundEntry('mist_blue', 'Niebla Azul', null, Rarity.common),
    _BackgroundEntry('mist_rose', 'Niebla Rosa', null, Rarity.common),
    _BackgroundEntry('mist_mint', 'Niebla Menta', null, Rarity.common),
    _BackgroundEntry('mist_violet', 'Niebla Violeta', null, Rarity.common),
    _BackgroundEntry('mist_amber', 'Niebla Ámbar', null, Rarity.common),
    _BackgroundEntry('dots_night', 'Puntos de Luz', null, Rarity.common),
    _BackgroundEntry('silk_waves', 'Olas de Seda', null, Rarity.common),
    _BackgroundEntry('hive', 'Panal', null, Rarity.common),
    _BackgroundEntry('leaves', 'Hojas', null, Rarity.common),
    _BackgroundEntry('sakura_night', 'Noche Sakura', null, Rarity.common),
    _BackgroundEntry('snowfall', 'Nevada', null, Rarity.common),
    _BackgroundEntry('starfield', 'Cielo Estrellado', null, Rarity.common),
    _BackgroundEntry('dark_wood', 'Madera Noble', null, Rarity.common),
    _BackgroundEntry('black_marble', 'Mármol Negro', null, Rarity.common),
    _BackgroundEntry('circuit_board', 'Circuitos', null, Rarity.common),
    _BackgroundEntry('mandala', 'Mandala', null, Rarity.common),
    _BackgroundEntry('sweet_hearts', 'Corazones Dulces', null, Rarity.common),
    _BackgroundEntry('paw_trail', 'Huellas', null, Rarity.common),
    _BackgroundEntry('terrazzo', 'Terrazo', null, Rarity.common),
    _BackgroundEntry('sun_rays', 'Rayos de Sol', null, Rarity.common),
    _BackgroundEntry('city_night', 'Ciudad Nocturna', null, Rarity.common),
    _BackgroundEntry('firefly_meadow', 'Luciérnagas', 3, Rarity.rare, BackgroundMotion.fireflies),
    _BackgroundEntry('calm_bubbles', 'Burbujas Serenas', 7, Rarity.rare, BackgroundMotion.bubbles),
    _BackgroundEntry('plain_wine', 'Vino', null, Rarity.common),
    _BackgroundEntry('plain_pine', 'Pino', null, Rarity.common),
    _BackgroundEntry('plain_slate', 'Pizarra', null, Rarity.common),
    _BackgroundEntry('polka_pink', 'Lunares', null, Rarity.common),
    _BackgroundEntry('zigzag_teal', 'Zigzag', null, Rarity.common),
    _BackgroundEntry('argyle_blue', 'Rombos', null, Rarity.common),
    _BackgroundEntry('rings_violet', 'Ondas', null, Rarity.common),
    _BackgroundEntry('confetti_night', 'Confeti', null, Rarity.common),
    _BackgroundEntry('quiet_snow', 'Nieve Quieta', 9, Rarity.rare, BackgroundMotion.snow),
    _BackgroundEntry('gentle_rain', 'Llovizna', 11, Rarity.rare, BackgroundMotion.rain),
    _BackgroundEntry('falling_petals', 'Pétalos', 13, Rarity.rare, BackgroundMotion.petals),
    _BackgroundEntry('soft_lights', 'Luces Suaves', 17, Rarity.rare, BackgroundMotion.glow),
    _BackgroundEntry('obsidian_flare', 'Obsidiana', 4, Rarity.rare),
    _BackgroundEntry('desert_dunes', 'Dunas', 6, Rarity.rare),
    _BackgroundEntry('crimson_rift', 'Atardecer Carmesí', 8, Rarity.rare),
    _BackgroundEntry('bamboo_grove', 'Bambusal', 10, Rarity.rare),
    _BackgroundEntry('old_library', 'Biblioteca', 14, Rarity.rare),
    _BackgroundEntry('origami', 'Origami', 16, Rarity.rare),
    _BackgroundEntry('coral_reef', 'Arrecife', 20, Rarity.rare, BackgroundMotion.bubbles),
    _BackgroundEntry('cloud_sea', 'Mar de Nubes', 22, Rarity.rare),
    _BackgroundEntry('lighthouse', 'El Faro', 24, Rarity.rare),
    _BackgroundEntry('lavender_field', 'Campo Lavanda', 26, Rarity.rare),
    _BackgroundEntry('red_canyon', 'Cañón Rojo', 33, Rarity.rare),
    _BackgroundEntry('penguin_ice', 'Témpanos', 37, Rarity.rare, BackgroundMotion.snow),
    _BackgroundEntry('shadow_glass', 'Vitral Sombrío', 12, Rarity.epic),
    _BackgroundEntry('void_ember', 'Nebulosa Espiral', 18, Rarity.epic, BackgroundMotion.twinkle),
    _BackgroundEntry('infernal_crystal', 'Geoda', 25, Rarity.epic),
    _BackgroundEntry('rainy_window', 'Noche de Lluvia', 28, Rarity.epic, BackgroundMotion.rain),
    _BackgroundEntry('autumn_park', 'Parque en Otoño', 31, Rarity.epic, BackgroundMotion.leaves),
    _BackgroundEntry('lantern_sky', 'Cielo de Faroles', 40, Rarity.epic, BackgroundMotion.embers),
    _BackgroundEntry('paper_city', 'Ciudad de Papel', 42, Rarity.epic),
    _BackgroundEntry('crystal_cave', 'Cueva de Cristal', 45, Rarity.epic, BackgroundMotion.twinkle),
    _BackgroundEntry('blossom_hill', 'Colina en Flor', 48, Rarity.epic, BackgroundMotion.petals),
    _BackgroundEntry('mushroom_glade', 'Claro de Setas', 52, Rarity.epic, BackgroundMotion.fireflies),
    _BackgroundEntry('deep_trench', 'Fosa Marina', 58, Rarity.epic, BackgroundMotion.bubbles),
    _BackgroundEntry('twin_moons', 'Dos Lunas', 63, Rarity.epic, BackgroundMotion.twinkle),
    _BackgroundEntry('molten_depths', 'Fondo del Mar', 35, Rarity.legendary, BackgroundMotion.bubbles),
    _BackgroundEntry('abyss_core', 'Aurora Polar', 50, Rarity.legendary, BackgroundMotion.glow),
    _BackgroundEntry('spiral_galaxy', 'Galaxia Lejana', 55, Rarity.legendary, BackgroundMotion.twinkle),
    _BackgroundEntry('volcano', 'Volcán Dormido', 60, Rarity.legendary, BackgroundMotion.embers),
    _BackgroundEntry('shadow_veil', 'Luna Llena', 65, Rarity.legendary, BackgroundMotion.twinkle),
    _BackgroundEntry('sunken_ruins', 'Ruinas Hundidas', 68, Rarity.legendary, BackgroundMotion.bubbles),
    _BackgroundEntry('snow_village', 'Aldea Nevada', 70, Rarity.legendary, BackgroundMotion.snow),
    _BackgroundEntry('ember_castle', 'Castillo en Brasas', 73, Rarity.legendary, BackgroundMotion.embers),
    _BackgroundEntry('jellyfish', 'Medusas', 75, Rarity.legendary, BackgroundMotion.bubbles),
    _BackgroundEntry('meteor_night', 'Noche de Meteoros', 78, Rarity.legendary, BackgroundMotion.comets),
    _BackgroundEntry('pagoda', 'Pagoda', 80, Rarity.legendary, BackgroundMotion.petals),
    _BackgroundEntry('ringed_world', 'Mundo Anillado', 83, Rarity.legendary, BackgroundMotion.comets),
    _BackgroundEntry('world_tree', 'Árbol del Mundo', 96, Rarity.legendary, BackgroundMotion.leaves),
    _BackgroundEntry('black_hole', 'Agujero Negro', 85, Rarity.mythic, BackgroundMotion.comets),
    _BackgroundEntry('dragon_temple', 'Templo del Dragón', 88, Rarity.mythic, BackgroundMotion.embers),
    _BackgroundEntry('sky_gate', 'Puerta Celestial', 91, Rarity.mythic, BackgroundMotion.glow),
    _BackgroundEntry('enchanted_forest', 'Bosque Encantado', 94, Rarity.mythic, BackgroundMotion.fireflies),
    _BackgroundEntry('crystal_palace', 'Palacio de Hielo', 97, Rarity.mythic, BackgroundMotion.snow),
    _BackgroundEntry('cosmic_ocean', 'Océano Cósmico', 100, Rarity.mythic, BackgroundMotion.glow),
  ];

  static List<BackgroundCosmetic> _buildCatalog(List<_BackgroundEntry> entries) {
    return [
      for (final e in entries)
        BackgroundCosmetic(
          id: e.id,
          name: e.name,
          assetPath: 'assets/cosmetics/backgrounds/${e.rarity.name}/${e.id}.webp',
          unlockLevel: e.unlockLevel,
          rarity: e.rarity,
          motion: e.motion,
        ),
    ];
  }
}

class _BackgroundEntry {
  final String id;
  final String _name;
  String get name => tr(_name);
  final int? unlockLevel;
  final Rarity rarity;
  final BackgroundMotion? motion;

  const _BackgroundEntry(this.id, String name, this.unlockLevel, this.rarity, [this.motion]) : _name = name;
}
