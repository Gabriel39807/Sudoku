import '../../../ui/currency/currency_type.dart';
import 'consumable_type.dart';
import 'economy_config.dart';

class ShopCosmetic {
  final String id;
  final String name;
  final int gemCost;
  final String rarity;
  final String type; // 'background' | 'frame' | 'avatar'

  const ShopCosmetic({
    required this.id,
    required this.name,
    required this.gemCost,
    this.rarity = 'common',
    required this.type,
  });
}

/// One purchasable offer of a consumable (a single unit or a pack).
///
/// It is paid with tokens OR gems: exactly one of [tokenCost] and [gemCost]
/// is set.
class ShopConsumable {
  final String id;
  final String name;
  final String description;
  final ConsumableType type;
  final int? tokenCost;
  final int? gemCost;
  final int quantity; // how many units you get

  const ShopConsumable({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.tokenCost,
    this.gemCost,
    required this.quantity,
  }) : assert((tokenCost == null) != (gemCost == null),
            'a consumable is paid with tokens or gems, not both');

  CurrencyType get currency => gemCost != null ? CurrencyType.gems : CurrencyType.tokens;

  /// Price in [currency].
  int get price => gemCost ?? tokenCost!;
}

/// Several consumables sold together, cheaper than one by one.
class ShopPack {
  final String id;
  final String name;
  final Map<ConsumableType, int> contents;
  final int? tokenCost;
  final int? gemCost;

  const ShopPack({
    required this.id,
    required this.name,
    required this.contents,
    this.tokenCost,
    this.gemCost,
  }) : assert((tokenCost == null) != (gemCost == null),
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
  final String name;
  final int gemCost;
  final String rarity;

  const ShopAvatar({
    required this.id,
    required this.name,
    required this.gemCost,
    this.rarity = 'common',
  });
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
    ShopCosmetic(id: 'premium_void', name: 'Void', gemCost: 650, rarity: 'epic', type: 'background'),
    ShopCosmetic(id: 'premium_neon', name: 'Neon', gemCost: 1100, rarity: 'legendary', type: 'background'),
  ];

  static const List<ShopCosmetic> premiumFrames = [
    ShopCosmetic(id: 'premium_royal', name: 'Royal', gemCost: 500, rarity: 'rare', type: 'frame'),
    ShopCosmetic(id: 'premium_void_frame', name: 'Void Frame', gemCost: 750, rarity: 'epic', type: 'frame'),
  ];

  static const List<ShopAvatar> premiumAvatars = [
    // ── COMMON ──
    ShopAvatar(id: 'geo_circle', name: 'Círculo', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'geo_square', name: 'Cuadrado', gemCost: 100, rarity: 'common'),
    ShopAvatar(id: 'geo_triangle', name: 'Triángulo', gemCost: 120, rarity: 'common'),
    ShopAvatar(id: 'geo_hex', name: 'Hexágono', gemCost: 130, rarity: 'common'),
    ShopAvatar(id: 'geo_diamond', name: 'Diamante', gemCost: 150, rarity: 'common'),
    // ── RARE ──
    ShopAvatar(id: 'element_fire', name: 'Llama', gemCost: 250, rarity: 'rare'),
    ShopAvatar(id: 'element_frost', name: 'Escarcha', gemCost: 250, rarity: 'rare'),
    ShopAvatar(id: 'element_neon', name: 'Neón', gemCost: 300, rarity: 'rare'),
    ShopAvatar(id: 'element_rune', name: 'Runa', gemCost: 350, rarity: 'rare'),
    ShopAvatar(id: 'element_crystal', name: 'Cristal', gemCost: 400, rarity: 'rare'),
    // ── EPIC ──
    ShopAvatar(id: 'theme_cyber', name: 'Cyber', gemCost: 600, rarity: 'epic'),
    ShopAvatar(id: 'theme_cosmic', name: 'Cósmico', gemCost: 700, rarity: 'epic'),
    ShopAvatar(id: 'theme_glitch', name: 'Glitch', gemCost: 800, rarity: 'epic'),
    ShopAvatar(id: 'theme_crown', name: 'Corona', gemCost: 900, rarity: 'epic'),
    // ── LEGENDARY ──
    ShopAvatar(id: 'legend_dragon', name: 'Dragón', gemCost: 1200, rarity: 'legendary'),
    ShopAvatar(id: 'legend_phoenix', name: 'Fénix', gemCost: 1400, rarity: 'legendary'),
    ShopAvatar(id: 'legend_eclipse', name: 'Eclipse', gemCost: 1600, rarity: 'legendary'),
    ShopAvatar(id: 'legend_void', name: 'Vacío', gemCost: 1800, rarity: 'legendary'),
    // ── MYTHIC ──
    ShopAvatar(id: 'mythic_aether', name: 'Aether', gemCost: 2500, rarity: 'mythic'),
    ShopAvatar(id: 'mythic_eternity', name: 'Eternidad', gemCost: 3000, rarity: 'mythic'),
  ];

  static const List<ShopAvatar> premiumAvatarFrames = [
    // ── COMMON ──
    ShopAvatar(id: 'frame_metallic', name: 'Metálico', gemCost: 150, rarity: 'common'),
    ShopAvatar(id: 'frame_minimal', name: 'Minimal', gemCost: 200, rarity: 'common'),
    // ── RARE ──
    ShopAvatar(id: 'frame_energy', name: 'Energía', gemCost: 400, rarity: 'rare'),
    ShopAvatar(id: 'frame_crystal', name: 'Cristal', gemCost: 500, rarity: 'rare'),
    // ── EPIC ──
    ShopAvatar(id: 'frame_neon', name: 'Neón', gemCost: 1000, rarity: 'epic'),
    ShopAvatar(id: 'frame_cosmic', name: 'Anillo Cósmico', gemCost: 1200, rarity: 'epic'),
    // ── LEGENDARY ──
    ShopAvatar(id: 'frame_dragon', name: 'Aura de Dragón', gemCost: 2000, rarity: 'legendary'),
    ShopAvatar(id: 'frame_phoenix', name: 'Llama de Fénix', gemCost: 2300, rarity: 'legendary'),
    // ── MYTHIC ──
    ShopAvatar(id: 'frame_void', name: 'Orbital del Vacío', gemCost: 3500, rarity: 'mythic'),
    ShopAvatar(id: 'frame_aether', name: 'Halo Etéreo', gemCost: 4000, rarity: 'mythic'),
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
