import '../../../ui/currency/currency_type.dart';
import 'consumable_type.dart';
import 'economy_config.dart';
import '../../../l10n/catalog/catalog.dart';

class ShopCosmetic {
  final String id;
  final String _name;
  String get name => tr(_name);
  final int gemCost;
  final String rarity;
  final String type; // 'background' | 'frame' | 'avatar'

  const ShopCosmetic({
    required this.id,
    required String name,
    required this.gemCost,
    this.rarity = 'common',
    required this.type,
  }) : _name = name;
}

/// One purchasable offer of a consumable (a single unit or a pack).
///
/// It is paid with tokens OR gems: exactly one of [tokenCost] and [gemCost]
/// is set.
class ShopConsumable {
  final String id;
  final String _name;
  String get name => tr(_name);
  final String _description;
  String get description => tr(_description);
  final ConsumableType type;
  final int? tokenCost;
  final int? gemCost;
  final int quantity; // how many units you get

  const ShopConsumable({
    required this.id,
    required String name,
    required String description,
    required this.type,
    this.tokenCost,
    this.gemCost,
    required this.quantity,
  }) : _name = name, _description = description, assert((tokenCost == null) != (gemCost == null),
            'a consumable is paid with tokens or gems, not both');

  CurrencyType get currency => gemCost != null ? CurrencyType.gems : CurrencyType.tokens;

  /// Price in [currency].
  int get price => gemCost ?? tokenCost!;
}

/// Several consumables sold together, cheaper than one by one.
class ShopPack {
  final String id;
  final String _name;
  String get name => tr(_name);
  final Map<ConsumableType, int> contents;
  final int? tokenCost;
  final int? gemCost;

  const ShopPack({
    required this.id,
    required String name,
    required this.contents,
    this.tokenCost,
    this.gemCost,
  }) : _name = name, assert((tokenCost == null) != (gemCost == null),
            'a pack is paid with tokens or gems, not both');

  CurrencyType get currency => gemCost != null ? CurrencyType.gems : CurrencyType.tokens;

  /// Price in [currency].
  int get price => gemCost ?? tokenCost!;

  /// What the same contents cost with the cheapest offers of the shop.
  int get separatePrice {
    var total = 0;
    for (final MapEntry(key: type, value: amount) in contents.entries) {
      final offers = ShopCatalog.offersFor(type).where((o) => o.currency == currency);
      final best = List<int>.filled(amount + 1, 0);
      for (var n = 1; n <= amount; n++) {
        best[n] = offers
            .where((o) => o.quantity <= n)
            .map((o) => best[n - o.quantity] + o.price)
            .reduce((a, b) => a < b ? a : b);
      }
      total += best[amount];
    }
    return total;
  }
}

class ShopAvatar {
  final String id;
  final String _name;
  String get name => tr(_name);
  final int gemCost;
  final String rarity;

  const ShopAvatar({
    required this.id,
    required String name,
    required this.gemCost,
    this.rarity = 'common',
  }) : _name = name;
}

class ShopCatalog {
  static const packs = <ShopPack>[
    ShopPack(
      id: 'pack_starter',
      name: 'Pack Arranque',
      contents: {ConsumableType.hint: 5, ConsumableType.advancedNote: 10},
      tokenCost: 48,
    ),
    ShopPack(
      id: 'pack_rescue',
      name: 'Pack Rescate',
      contents: {
        ConsumableType.errorShield: 2,
        ConsumableType.timeFreeze: 2,
        ConsumableType.revive: 1,
      },
      gemCost: 58,
    ),
    ShopPack(
      id: 'pack_expert',
      name: 'Pack Experto',
      contents: {ConsumableType.hint: 15, ConsumableType.advancedNote: 10},
      tokenCost: 99,
    ),
  ];

  static const List<ShopCosmetic> premiumBackgrounds = [
    ShopCosmetic(id: 'meteor_night', name: 'Noche de Meteoros', gemCost: 1400, rarity: 'legendary', type: 'background'),
    ShopCosmetic(id: 'world_tree', name: 'Árbol del Mundo', gemCost: 1400, rarity: 'legendary', type: 'background'),
  ];

  static const List<ShopCosmetic> premiumFrames = [
    ShopCosmetic(id: 'board_storm', name: 'Tormenta de Rayos', gemCost: 2200, rarity: 'legendary', type: 'frame'),
    ShopCosmetic(id: 'board_comet', name: 'Cometa', gemCost: 2200, rarity: 'legendary', type: 'frame'),
  ];

  static const List<ShopAvatar> premiumAvatars = [
    // ── COMMON ──
    ShopAvatar(id: 'geo_circle', name: 'Michi', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'geo_square', name: 'Toby', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'geo_triangle', name: 'Ranita', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'geo_hex', name: 'Pingu', gemCost: 130, rarity: 'common'),
    ShopAvatar(id: 'geo_diamond', name: 'Panda', gemCost: 150, rarity: 'common'),
    ShopAvatar(id: 'land_beach', name: 'Playa', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'land_forest', name: 'Bosque', gemCost: 130, rarity: 'common'),
    ShopAvatar(id: 'char_chick', name: 'Pollito', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'char_pig', name: 'Cerdito', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'char_monkey', name: 'Monito', gemCost: 130, rarity: 'common'),
    ShopAvatar(id: 'char_bear', name: 'Osito', gemCost: 140, rarity: 'common'),
    ShopAvatar(id: 'land_meadow', name: 'Pradera', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'land_balloon', name: 'Globo', gemCost: 140, rarity: 'common'),
    ShopAvatar(id: 'food_donut', name: 'Dona', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'food_icecream', name: 'Helado', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'food_watermelon', name: 'Sandía', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'thing_ball', name: 'Balón', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'thing_dice', name: 'Dado', gemCost: 130, rarity: 'common'),
    ShopAvatar(id: 'char_girl', name: 'Lucía', gemCost: 140, rarity: 'common'),
    ShopAvatar(id: 'char_boy', name: 'Mateo', gemCost: 140, rarity: 'common'),
    // ── RARE ──
    ShopAvatar(id: 'element_fire', name: 'Zorro', gemCost: 250, rarity: 'rare'),
    ShopAvatar(id: 'element_rune', name: 'Búho', gemCost: 350, rarity: 'rare'),
    ShopAvatar(id: 'element_crystal', name: 'Conejita', gemCost: 400, rarity: 'rare'),
    ShopAvatar(id: 'char_koala', name: 'Koala', gemCost: 300, rarity: 'rare'),
    ShopAvatar(id: 'element_frost', name: 'Montaña', gemCost: 250, rarity: 'rare'),
    ShopAvatar(id: 'element_neon', name: 'Ciudad Neón', gemCost: 300, rarity: 'rare'),
    ShopAvatar(id: 'land_desert', name: 'Desierto', gemCost: 350, rarity: 'rare'),
    ShopAvatar(id: 'char_tiger', name: 'Tigre', gemCost: 350, rarity: 'rare'),
    ShopAvatar(id: 'char_axolotl', name: 'Ajolote', gemCost: 400, rarity: 'rare'),
    ShopAvatar(id: 'char_raccoon', name: 'Mapache', gemCost: 300, rarity: 'rare'),
    ShopAvatar(id: 'char_deer', name: 'Ciervo', gemCost: 320, rarity: 'rare'),
    ShopAvatar(id: 'land_lighthouse', name: 'Faro', gemCost: 300, rarity: 'rare'),
    ShopAvatar(id: 'land_autumn', name: 'Otoño', gemCost: 320, rarity: 'rare'),
    ShopAvatar(id: 'food_burger', name: 'Hamburguesa', gemCost: 350, rarity: 'rare'),
    ShopAvatar(id: 'food_cupcake', name: 'Cupcake', gemCost: 300, rarity: 'rare'),
    ShopAvatar(id: 'thing_gamepad', name: 'Control', gemCost: 380, rarity: 'rare'),
    ShopAvatar(id: 'thing_guitar', name: 'Guitarra', gemCost: 360, rarity: 'rare'),
    ShopAvatar(id: 'char_chef', name: 'Chef', gemCost: 320, rarity: 'rare'),
    ShopAvatar(id: 'char_detective', name: 'Detective', gemCost: 400, rarity: 'rare'),
    // ── EPIC ──
    ShopAvatar(id: 'theme_cyber', name: 'Robot', gemCost: 600, rarity: 'epic'),
    ShopAvatar(id: 'theme_cosmic', name: 'Astronauta', gemCost: 700, rarity: 'epic'),
    ShopAvatar(id: 'theme_glitch', name: 'Marcianito', gemCost: 800, rarity: 'epic'),
    ShopAvatar(id: 'theme_crown', name: 'Rey León', gemCost: 900, rarity: 'epic'),
    ShopAvatar(id: 'char_ninja', name: 'Ninja', gemCost: 850, rarity: 'epic'),
    ShopAvatar(id: 'land_sakura', name: 'Sakura', gemCost: 800, rarity: 'epic'),
    ShopAvatar(id: 'char_pirate', name: 'Pirata', gemCost: 750, rarity: 'epic'),
    ShopAvatar(id: 'char_wizard', name: 'Mago', gemCost: 850, rarity: 'epic'),
    ShopAvatar(id: 'char_mermaid', name: 'Sirena', gemCost: 900, rarity: 'epic'),
    ShopAvatar(id: 'char_samurai', name: 'Samurái', gemCost: 900, rarity: 'epic'),
    ShopAvatar(id: 'land_reef', name: 'Arrecife', gemCost: 700, rarity: 'epic'),
    ShopAvatar(id: 'land_candy', name: 'País Dulce', gemCost: 800, rarity: 'epic'),
    ShopAvatar(id: 'food_pizza', name: 'Pizza', gemCost: 700, rarity: 'epic'),
    ShopAvatar(id: 'food_boba', name: 'Té de Burbujas', gemCost: 680, rarity: 'epic'),
    ShopAvatar(id: 'thing_rocket', name: 'Cohete', gemCost: 850, rarity: 'epic'),
    ShopAvatar(id: 'thing_headphones', name: 'Audífonos', gemCost: 750, rarity: 'epic'),
    ShopAvatar(id: 'char_hero', name: 'Superhéroe', gemCost: 900, rarity: 'epic'),
    ShopAvatar(id: 'char_princess', name: 'Princesa', gemCost: 900, rarity: 'epic'),
    // ── LEGENDARY ──
    ShopAvatar(id: 'legend_dragon', name: 'Dragón', gemCost: 1200, rarity: 'legendary'),
    ShopAvatar(id: 'legend_phoenix', name: 'Fénix', gemCost: 1400, rarity: 'legendary'),
    ShopAvatar(id: 'legend_unicorn', name: 'Unicornio', gemCost: 1500, rarity: 'legendary'),
    ShopAvatar(id: 'legend_eclipse', name: 'Eclipse', gemCost: 1600, rarity: 'legendary'),
    ShopAvatar(id: 'legend_void', name: 'Galaxia', gemCost: 1800, rarity: 'legendary'),
    ShopAvatar(id: 'legend_aurora', name: 'Aurora', gemCost: 1700, rarity: 'legendary'),
    ShopAvatar(id: 'legend_kitsune', name: 'Kitsune', gemCost: 1600, rarity: 'legendary'),
    ShopAvatar(id: 'legend_wolf', name: 'Lobo Astral', gemCost: 1700, rarity: 'legendary'),
    ShopAvatar(id: 'legend_castle', name: 'Castillo', gemCost: 1500, rarity: 'legendary'),
    ShopAvatar(id: 'legend_crystal', name: 'Cueva de Cristal', gemCost: 1800, rarity: 'legendary'),
    ShopAvatar(id: 'food_cake', name: 'Pastel Real', gemCost: 1500, rarity: 'legendary'),
    ShopAvatar(id: 'thing_car', name: 'Auto Turbo', gemCost: 1600, rarity: 'legendary'),
    ShopAvatar(id: 'thing_sword', name: 'Espada Mágica', gemCost: 1800, rarity: 'legendary'),
    ShopAvatar(id: 'char_skull', name: 'Calavera Neón', gemCost: 1700, rarity: 'legendary'),
    // ── MYTHIC ──
    ShopAvatar(id: 'mythic_eternity', name: 'Eternidad', gemCost: 3000, rarity: 'mythic'),
    ShopAvatar(id: 'mythic_aether', name: 'Isla Celeste', gemCost: 2500, rarity: 'mythic'),
    ShopAvatar(id: 'mythic_ocean', name: 'Ballena Cósmica', gemCost: 2800, rarity: 'mythic'),
    ShopAvatar(id: 'mythic_volcano', name: 'Volcán', gemCost: 2700, rarity: 'mythic'),
    ShopAvatar(id: 'mythic_golden', name: 'Dragón Dorado', gemCost: 3000, rarity: 'mythic'),
    ShopAvatar(id: 'mythic_rainbow', name: 'Reino Arcoíris', gemCost: 2900, rarity: 'mythic'),
    ShopAvatar(id: 'food_apple', name: 'Manzana Dorada', gemCost: 2800, rarity: 'mythic'),
    ShopAvatar(id: 'thing_trophy', name: 'Copa Suprema', gemCost: 3000, rarity: 'mythic'),
  ];

  static const List<ShopAvatar> premiumAvatarFrames = [
    // ── COMMON ──
    ShopAvatar(id: 'frame_metallic', name: 'Metálico', gemCost: 150, rarity: 'common'),
    ShopAvatar(id: 'frame_minimal', name: 'Minimal', gemCost: 200, rarity: 'common'),
    ShopAvatar(id: 'frame_ocean', name: 'Azul Mar', gemCost: 150, rarity: 'common'),
    ShopAvatar(id: 'frame_rose', name: 'Rosa Chicle', gemCost: 160, rarity: 'common'),
    ShopAvatar(id: 'frame_lime', name: 'Verde Lima', gemCost: 160, rarity: 'common'),
    ShopAvatar(id: 'frame_gold', name: 'Dorado', gemCost: 200, rarity: 'common'),
    ShopAvatar(id: 'frame_rainbow', name: 'Arcoíris', gemCost: 200, rarity: 'common'),
    ShopAvatar(id: 'frame_red', name: 'Rojo Cereza', gemCost: 150, rarity: 'common'),
    ShopAvatar(id: 'frame_violet', name: 'Violeta', gemCost: 160, rarity: 'common'),
    ShopAvatar(id: 'frame_orange', name: 'Mandarina', gemCost: 160, rarity: 'common'),
    ShopAvatar(id: 'frame_black', name: 'Obsidiana', gemCost: 190, rarity: 'common'),
    ShopAvatar(id: 'frame_copper', name: 'Cobre', gemCost: 180, rarity: 'common'),
    ShopAvatar(id: 'frame_mint', name: 'Menta', gemCost: 170, rarity: 'common'),
    ShopAvatar(id: 'frame_sky', name: 'Cielo', gemCost: 170, rarity: 'common'),
    ShopAvatar(id: 'frame_stripes', name: 'Marinero', gemCost: 180, rarity: 'common'),
    ShopAvatar(id: 'frame_bee', name: 'Abejita', gemCost: 180, rarity: 'common'),
    ShopAvatar(id: 'frame_pearls', name: 'Perlas', gemCost: 200, rarity: 'common'),
    ShopAvatar(id: 'frame_gumballs', name: 'Bolitas Dulces', gemCost: 200, rarity: 'common'),
    ShopAvatar(id: 'frame_scallop', name: 'Galleta', gemCost: 170, rarity: 'common'),
    ShopAvatar(id: 'frame_petal', name: 'Encaje', gemCost: 190, rarity: 'common'),
    ShopAvatar(id: 'frame_pixel', name: 'Píxel', gemCost: 200, rarity: 'common'),
    // ── RARE ──
    ShopAvatar(id: 'frame_energy', name: 'Energía', gemCost: 400, rarity: 'rare'),
    ShopAvatar(id: 'frame_crystal', name: 'Cristal', gemCost: 500, rarity: 'rare'),
    ShopAvatar(id: 'frame_flowers', name: 'Flores', gemCost: 420, rarity: 'rare'),
    ShopAvatar(id: 'frame_laurel', name: 'Laurel', gemCost: 450, rarity: 'rare'),
    ShopAvatar(id: 'frame_hearts', name: 'Corazones', gemCost: 400, rarity: 'rare'),
    ShopAvatar(id: 'frame_candy', name: 'Caramelo', gemCost: 460, rarity: 'rare'),
    ShopAvatar(id: 'frame_paws', name: 'Huellitas', gemCost: 400, rarity: 'rare'),
    ShopAvatar(id: 'frame_paws_pink', name: 'Patitas Rosas', gemCost: 420, rarity: 'rare'),
    ShopAvatar(id: 'frame_clover', name: 'Trébol', gemCost: 440, rarity: 'rare'),
    ShopAvatar(id: 'frame_notes', name: 'Melodía', gemCost: 450, rarity: 'rare'),
    ShopAvatar(id: 'frame_snowflake', name: 'Copos', gemCost: 430, rarity: 'rare'),
    ShopAvatar(id: 'frame_sea', name: 'Oleaje', gemCost: 460, rarity: 'rare'),
    ShopAvatar(id: 'frame_confetti', name: 'Cumpleaños', gemCost: 440, rarity: 'rare'),
    ShopAvatar(id: 'frame_gears', name: 'Engranaje', gemCost: 480, rarity: 'rare'),
    ShopAvatar(id: 'frame_emerald', name: 'Esmeraldas', gemCost: 500, rarity: 'rare'),
    ShopAvatar(id: 'frame_sapphire', name: 'Zafiros', gemCost: 500, rarity: 'rare'),
    ShopAvatar(id: 'frame_lavender', name: 'Lavanda', gemCost: 420, rarity: 'rare'),
    ShopAvatar(id: 'frame_olive', name: 'Olivo', gemCost: 450, rarity: 'rare'),
    ShopAvatar(id: 'frame_love', name: 'Latidos', gemCost: 480, rarity: 'rare'),
    ShopAvatar(id: 'frame_mintcandy', name: 'Menta Dulce', gemCost: 460, rarity: 'rare'),
    // ── EPIC ──
    ShopAvatar(id: 'frame_neon', name: 'Neón', gemCost: 1000, rarity: 'epic'),
    ShopAvatar(id: 'frame_cosmic', name: 'Anillo Cósmico', gemCost: 1200, rarity: 'epic'),
    ShopAvatar(id: 'frame_bloom', name: 'Jardín al Viento', gemCost: 1100, rarity: 'epic'),
    ShopAvatar(id: 'frame_ice', name: 'Escarcha', gemCost: 1050, rarity: 'epic'),
    ShopAvatar(id: 'frame_bubbles', name: 'Burbujas', gemCost: 1000, rarity: 'epic'),
    ShopAvatar(id: 'frame_stars', name: 'Lluvia de Estrellas', gemCost: 1150, rarity: 'epic'),
    ShopAvatar(id: 'frame_butterflies', name: 'Mariposas', gemCost: 1150, rarity: 'epic'),
    ShopAvatar(id: 'frame_monarch', name: 'Monarcas', gemCost: 1100, rarity: 'epic'),
    ShopAvatar(id: 'frame_blizzard', name: 'Ventisca', gemCost: 1050, rarity: 'epic'),
    ShopAvatar(id: 'frame_tide', name: 'Marea Viva', gemCost: 1000, rarity: 'epic'),
    ShopAvatar(id: 'frame_party', name: 'Fiesta', gemCost: 1000, rarity: 'epic'),
    ShopAvatar(id: 'frame_concert', name: 'Concierto', gemCost: 1100, rarity: 'epic'),
    ShopAvatar(id: 'frame_clockwork', name: 'Relojería', gemCost: 1150, rarity: 'epic'),
    ShopAvatar(id: 'frame_retro', name: 'Arcade', gemCost: 1100, rarity: 'epic'),
    ShopAvatar(id: 'frame_toxic', name: 'Ácido', gemCost: 1200, rarity: 'epic'),
    ShopAvatar(id: 'frame_sunset', name: 'Neón Atardecer', gemCost: 1200, rarity: 'epic'),
    ShopAvatar(id: 'frame_lucky', name: 'Suerte Dorada', gemCost: 1050, rarity: 'epic'),
    ShopAvatar(id: 'frame_halloween', name: 'Noche de Brujas', gemCost: 1200, rarity: 'epic'),
    // ── LEGENDARY ──
    ShopAvatar(id: 'frame_dragon', name: 'Aura de Dragón', gemCost: 2000, rarity: 'legendary'),
    ShopAvatar(id: 'frame_phoenix', name: 'Llama de Fénix', gemCost: 2300, rarity: 'legendary'),
    ShopAvatar(id: 'frame_fire', name: 'Fuego Vivo', gemCost: 2100, rarity: 'legendary'),
    ShopAvatar(id: 'frame_storm', name: 'Tormenta de Rayos', gemCost: 2200, rarity: 'legendary'),
    ShopAvatar(id: 'frame_sakura', name: 'Torbellino Sakura', gemCost: 2150, rarity: 'legendary'),
    ShopAvatar(id: 'frame_comet', name: 'Cometa', gemCost: 2100, rarity: 'legendary'),
    ShopAvatar(id: 'frame_meteor', name: 'Meteoro Ígneo', gemCost: 2200, rarity: 'legendary'),
    ShopAvatar(id: 'frame_aurora', name: 'Aurora Boreal', gemCost: 2250, rarity: 'legendary'),
    ShopAvatar(id: 'frame_runes', name: 'Runas Antiguas', gemCost: 2150, rarity: 'legendary'),
    ShopAvatar(id: 'frame_vampire', name: 'Señor de la Noche', gemCost: 2200, rarity: 'legendary'),
    ShopAvatar(id: 'frame_redstorm', name: 'Rayo Carmesí', gemCost: 2250, rarity: 'legendary'),
    ShopAvatar(id: 'frame_greenfire', name: 'Fuego Esmeralda', gemCost: 2150, rarity: 'legendary'),
    ShopAvatar(id: 'frame_emberdragon', name: 'Dragón Carmesí', gemCost: 2300, rarity: 'legendary'),
    // ── MYTHIC ──
    ShopAvatar(id: 'frame_void', name: 'Orbital del Vacío', gemCost: 3500, rarity: 'mythic'),
    ShopAvatar(id: 'frame_aether', name: 'Halo Etéreo', gemCost: 4000, rarity: 'mythic'),
    ShopAvatar(id: 'frame_bluefire', name: 'Fuego Azul', gemCost: 3600, rarity: 'mythic'),
    ShopAvatar(id: 'frame_crown', name: 'Corona Real', gemCost: 3800, rarity: 'mythic'),
    ShopAvatar(id: 'frame_cosmos', name: 'Nebulosa', gemCost: 3600, rarity: 'mythic'),
    ShopAvatar(id: 'frame_arcane', name: 'Círculo Arcano', gemCost: 3800, rarity: 'mythic'),
    ShopAvatar(id: 'frame_icephoenix', name: 'Fénix de Hielo', gemCost: 3900, rarity: 'mythic'),
    ShopAvatar(id: 'frame_goldfire', name: 'Fuego Sagrado', gemCost: 4000, rarity: 'mythic'),
    ShopAvatar(id: 'frame_candyland', name: 'Mundo Dulce', gemCost: 1050, rarity: 'epic'),
    ShopAvatar(id: 'frame_soccer', name: 'Gran Gol', gemCost: 1000, rarity: 'epic'),
    ShopAvatar(id: 'frame_race', name: 'Autopista', gemCost: 1100, rarity: 'epic'),
    ShopAvatar(id: 'frame_panda', name: 'Pandas del Bambú', gemCost: 1150, rarity: 'epic'),
    ShopAvatar(id: 'frame_kittens', name: 'Michis Curiosos', gemCost: 1080, rarity: 'epic'),
    ShopAvatar(id: 'frame_beehive', name: 'La Colmena', gemCost: 1020, rarity: 'epic'),
    ShopAvatar(id: 'frame_xmas', name: 'Luces de Navidad', gemCost: 1180, rarity: 'epic'),
    ShopAvatar(id: 'frame_aquarium', name: 'Acuario', gemCost: 1200, rarity: 'epic'),
    ShopAvatar(id: 'frame_train', name: 'Expreso Mágico', gemCost: 2100, rarity: 'legendary'),
    ShopAvatar(id: 'frame_lanterns', name: 'Faroles de la Fortuna', gemCost: 2000, rarity: 'legendary'),
    ShopAvatar(id: 'frame_spooky', name: 'Calabazas Encantadas', gemCost: 2150, rarity: 'legendary'),
    ShopAvatar(id: 'frame_steampunk', name: 'El Relojero', gemCost: 2200, rarity: 'legendary'),
    ShopAvatar(id: 'frame_slime', name: 'Baba Traviesa', gemCost: 2050, rarity: 'legendary'),
    ShopAvatar(id: 'frame_castle', name: 'Castillo de Antorchas', gemCost: 2250, rarity: 'legendary'),
    ShopAvatar(id: 'frame_solar', name: 'Sistema Solar', gemCost: 3700, rarity: 'mythic'),
    ShopAvatar(id: 'frame_serpent', name: 'Dragón de la Perla', gemCost: 4000, rarity: 'mythic'),
    ShopAvatar(id: 'frame_pharaoh', name: 'Tesoro del Faraón', gemCost: 3900, rarity: 'mythic'),
    ShopAvatar(id: 'frame_fireworks', name: 'Fuegos Artificiales', gemCost: 3600, rarity: 'mythic'),
  ];

  /// Helpers paid with tokens.
  static const List<ShopConsumable> consumables = [
    ShopConsumable(id: 'hint_1', name: 'Pista', description: '1 pista instantánea', type: ConsumableType.hint, tokenCost: EconomyConfig.hintTokenCost, quantity: 1),
    ShopConsumable(id: 'hint_5', name: 'Pack x5 Pistas', description: '5 pistas con descuento', type: ConsumableType.hint, tokenCost: EconomyConfig.hintPack5TokenCost, quantity: 5),
    ShopConsumable(id: 'hint_15', name: 'Pack x15 Pistas', description: '15 pistas con el mejor descuento', type: ConsumableType.hint, tokenCost: EconomyConfig.hintPack15TokenCost, quantity: 15),
    ShopConsumable(id: 'adv_note_1', name: 'Nota Avanzada', description: '1 activación de notas avanzadas', type: ConsumableType.advancedNote, tokenCost: EconomyConfig.advancedNoteTokenCost, quantity: 1),
    ShopConsumable(id: 'adv_note_10', name: 'Pack x10 Notas', description: '10 activaciones con descuento', type: ConsumableType.advancedNote, tokenCost: EconomyConfig.advancedNotePack10TokenCost, quantity: 10),
    ShopConsumable(id: 'error_check', name: 'Revisar errores', description: 'Marca las celdas mal puestas del tablero', type: ConsumableType.errorCheck, tokenCost: EconomyConfig.errorCheckTokenCost, quantity: 1),
    ShopConsumable(id: 'eagle_eye', name: 'Ojo de águila', description: 'Resalta una celda con una jugada obvia', type: ConsumableType.eagleEye, tokenCost: EconomyConfig.eagleEyeTokenCost, quantity: 1),
  ];

  static const List<ShopConsumable> streakShields = [
    ShopConsumable(id: 'streak_shield', name: 'Protector de Racha', description: 'Evita perder tu racha durante 1 día de ausencia. Se consume automáticamente.', type: ConsumableType.streakShield, tokenCost: EconomyConfig.streakShieldTokenCost, quantity: 1),
    ShopConsumable(id: 'streak_shield_3', name: 'Pack x3 Protectores', description: '3 protectores con descuento para no perder tu racha.', type: ConsumableType.streakShield, tokenCost: EconomyConfig.streakShieldPack3TokenCost, quantity: 3),
  ];

  /// Premium consumables paid with gems.
  static const List<ShopConsumable> gemConsumables = [
    ShopConsumable(id: 'error_shield', name: 'Escudo de error', description: 'Absorbe 1 error sin perder tu partida perfecta', type: ConsumableType.errorShield, gemCost: EconomyConfig.errorShieldGemCost, quantity: 1),
    ShopConsumable(id: 'time_freeze', name: 'Congelar tiempo', description: 'Detiene el reloj durante 60 segundos', type: ConsumableType.timeFreeze, gemCost: EconomyConfig.timeFreezeGemCost, quantity: 1),
    ShopConsumable(id: 'revive', name: 'Revivir', description: 'Continúa tras una derrota con 1 error menos', type: ConsumableType.revive, gemCost: EconomyConfig.reviveGemCost, quantity: 1),
  ];

  /// Every consumable offer, in catalog order.
  static const List<ShopConsumable> allConsumables = [
    ...consumables,
    ...streakShields,
    ...gemConsumables,
  ];

  /// Offers of one consumable type, smallest quantity first.
  static List<ShopConsumable> offersFor(ConsumableType type) =>
      allConsumables.where((c) => c.type == type).toList()
        ..sort((a, b) => a.quantity.compareTo(b.quantity));
}
