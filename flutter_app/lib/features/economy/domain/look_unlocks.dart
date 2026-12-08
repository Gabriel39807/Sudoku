import 'dart:math' as math;

import '../../cosmetics/domain/collection_themes.dart';
import '../../../core/theme/theme_palette.dart';
import '../../../shared/rarity.dart';
import '../../cosmetics/domain/avatar_def.dart';
import '../../cosmetics/domain/avatar_frame_def.dart';
import '../../cosmetics/domain/background_catalog.dart';
import '../../cosmetics/domain/board_frame_catalog.dart';
import '../../customization/domain/game_background_theme.dart';
import 'quests.dart';
import 'shop_catalog.dart';
import '../../../l10n/catalog/catalog.dart';

/// Everything that can be worn.
enum LookKind { avatar, avatarFrame, boardFrame, background, sky, palette }

/// How one piece is obtained: free from the start, a prize for reaching
/// [level], sold for [gems], found in a [chest] or paid by a [quest]. Never
/// more than one of them.
class LookUnlock {
  final int? level;
  final int? gems;
  final bool chest;
  final Quest? quest;

  const LookUnlock._({this.level, this.gems, this.chest = false, this.quest});
  static const open = LookUnlock._();

  bool get free => level == null && gems == null && !chest && quest == null;

  String get label {
    if (level != null) return trf('Nivel {level}', {'level': level});
    if (gems != null) return trf('{gems} gemas', {'gems': gems});
    if (chest) return tr('En cofres');
    return quest?.label ?? '';
  }
}

typedef _Piece = ({String id, String name, Rarity rarity, bool free, int price, int? level});

class LookUnlocks {
  LookUnlocks._();

  static const _framePrices = {
    Rarity.common: 200,
    Rarity.rare: 450,
    Rarity.epic: 1100,
    Rarity.legendary: 2200,
    Rarity.mythic: 3600,
  };
  static const _skyPrice = 600;
  static const _palettePrice = 400;

  /// Specials are earned by feats of their own, so they are not listed.
  static List<String> ids(LookKind kind) => [for (final piece in _pieces[kind]!) piece.id];

  static LookUnlock of(LookKind kind, String id) => _rules[key(kind, id)] ?? LookUnlock.open;

  /// How a piece is saved among the purchases.
  static String key(LookKind kind, String id) => 'look_${kind.name}_$id';

  static String nameOf(LookKind kind, String id) => _pieces[kind]!.firstWhere((p) => p.id == id).name;

  static Rarity rarityOf(LookKind kind, String id) => _pieces[kind]!.firstWhere((p) => p.id == id).rarity;

  static String kindLabel(LookKind kind) => switch (kind) {
        LookKind.avatar => tr('Avatar'),
        LookKind.avatarFrame => tr('Marco de avatar'),
        LookKind.boardFrame => tr('Marco de tablero'),
        LookKind.background => tr('Fondo'),
        LookKind.sky => tr('Pantalla'),
        LookKind.palette => tr('Paleta'),
      };

  /// What the level up card says about the prizes of [level].
  static List<String> announcementsAt(int level) => [
        for (final kind in const [LookKind.boardFrame, LookKind.sky, LookKind.palette])
          for (final piece in _pieces[kind]!)
            if (of(kind, piece.id).level == level) '${kindLabel(kind)}: ${piece.name}',
      ];

  static int? _priceOf(List<ShopAvatar> shop, String id) {
    for (final item in shop) {
      if (item.id == id) return item.gemCost;
    }
    return null;
  }

  static int? _shelfPrice(LookKind kind, String id) {
    final shelf = switch (kind) {
      LookKind.background => ShopCatalog.premiumBackgrounds,
      LookKind.boardFrame => ShopCatalog.premiumFrames,
      _ => const <ShopCosmetic>[],
    };
    for (final item in shelf) {
      if (item.id == id) return item.gemCost;
    }
    return null;
  }

  static final Map<LookKind, List<_Piece>> _pieces = {
    LookKind.avatar: [
      for (final a in AvatarCatalog.all)
        (
          id: a.id,
          name: a.name,
          rarity: a.rarity,
          free: a.gemCost == 0 || a.id == AvatarCatalog.defaultId,
          price: _priceOf(ShopCatalog.premiumAvatars, a.id) ?? a.gemCost,
          level: null,
        ),
    ],
    LookKind.avatarFrame: [
      for (final f in AvatarFrameCatalog.all)
        (
          id: f.id,
          name: f.name,
          rarity: f.rarity,
          free: f.gemCost == 0 || f.id == AvatarFrameCatalog.defaultId,
          price: _priceOf(ShopCatalog.premiumAvatarFrames, f.id) ?? f.gemCost,
          level: null,
        ),
    ],
    LookKind.boardFrame: [
      for (var i = 0; i < GemFrameStyle.all.length; i++)
        (
          id: GemFrameStyle.all[i].id,
          name: GemFrameStyle.all[i].name,
          rarity: GemFrameStyle.all[i].rarity,
          free: GemFrameStyle.all[i].rarity == Rarity.common &&
              GemFrameStyle.all.take(i).where((f) => f.rarity == Rarity.common).length < 8,
          price: _framePrices[GemFrameStyle.all[i].rarity]!,
          level: null,
        ),
    ],
    LookKind.background: [
      for (final b in BackgroundCatalog.all)
        (
          id: b.id,
          name: b.name,
          rarity: b.rarity,
          free: b.unlockLevel == null,
          price: _framePrices[b.rarity]!,
          level: b.unlockLevel,
        ),
    ],
    LookKind.sky: [
      for (var i = 0; i < GameBackgroundTheme.values.length; i++)
        if (!GameBackgroundTheme.values[i].id.startsWith('sp_'))
          (
            id: GameBackgroundTheme.values[i].id,
            name: GameBackgroundTheme.values[i].label,
            rarity: Rarity.rare,
            free: i < 4,
            price: _skyPrice,
            level: null,
          ),
    ],
    LookKind.palette: [
      for (var i = 0; i < AppPalette.all.length; i++)
        (id: '$i', name: AppPalette.all[i].label, rarity: Rarity.rare, free: i < 4, price: _palettePrice, level: null),
    ],
  };

  static const _reclassified = {
    'firefly_meadow', 'calm_bubbles', 'quiet_snow', 'gentle_rain', 'falling_petals', 'soft_lights',
  };

  static final Map<String, LookUnlock> _rules = _build();

  /// Deals the pieces of every section into the same four sources, so no
  /// section lives off only one of them.
  static Map<String, LookUnlock> _build() {
    final rules = <String, LookUnlock>{};
    final prizes = <({String key, int rank})>[];
    final quests = <({String key, int rank})>[];
    for (final kind in LookKind.values) {
      // Chests only hold avatars, avatar frames and backgrounds.
      final chests = kind == LookKind.avatar || kind == LookKind.avatarFrame || kind == LookKind.background;
      final sources = chests ? const ['shop', 'chest', 'level', 'quest'] : const ['level', 'shop', 'quest'];
      var turn = 0;
      final pieces = _pieces[kind]!;
      bool isSet(_Piece p) => kind == LookKind.palette
          ? int.parse(p.id) >= pieces.length - collectionThemes.length
          : p.id.startsWith('col_');
      // Collections: shop, chests (or the shop) and level prizes, in turns.
      var set = 0;
      for (final piece in pieces.where(isSet)) {
        final name = key(kind, piece.id);
        final slot = set++ % 3;
        if (slot == 1 && chests) {
          rules[name] = const LookUnlock._(chest: true);
        } else if (slot == 2) {
          // Capped: later collections keep their prizes reachable.
          rules[name] = LookUnlock._(level: piece.level ?? math.min(99, 3 + set * 95 ~/ 241));
        } else {
          // Avatars and their frames already carry the collection price.
          final listed = kind == LookKind.avatar || kind == LookKind.avatarFrame;
          rules[name] = LookUnlock._(gems: listed ? piece.price : piece.price * 11 ~/ 20);
        }
      }
      for (final piece in pieces.where((p) => !isSet(p))) {
        if (piece.free) continue;
        final name = key(kind, piece.id);
        // Once free, now rare for moving: they keep an early level of their own
        // and do not shift how the other pieces are dealt.
        if (kind == LookKind.background && _reclassified.contains(piece.id)) {
          rules[name] = LookUnlock._(level: piece.level);
          continue;
        }
        // What the shop screen sells on its own shelf stays a shop piece.
        final shelf = _shelfPrice(kind, piece.id);
        if (shelf != null) {
          rules[name] = LookUnlock._(gems: shelf);
          continue;
        }
        final rank = piece.rarity.index * 1000 + turn;
        switch (sources[turn++ % sources.length]) {
          case 'shop':
            rules[name] = LookUnlock._(gems: piece.price);
          case 'chest':
            rules[name] = const LookUnlock._(chest: true);
          case 'quest':
            quests.add((key: name, rank: rank));
          default:
            // Backgrounds keep the level they always had.
            if (piece.level != null) {
              rules[name] = LookUnlock._(level: piece.level);
            } else {
              prizes.add((key: name, rank: rank));
            }
        }
      }
    }
    int byRank(({String key, int rank}) a, ({String key, int rank}) b) =>
        a.rank != b.rank ? a.rank.compareTo(b.rank) : a.key.compareTo(b.key);
    // The rarer the piece, the higher the level and the harder the quest.
    prizes.sort(byRank);
    quests.sort(byRank);
    for (var i = 0; i < prizes.length; i++) {
      rules[prizes[i].key] = LookUnlock._(level: 2 + i * 97 ~/ (prizes.length - 1));
    }
    for (var i = 0; i < quests.length; i++) {
      rules[quests[i].key] = LookUnlock._(quest: Quest.all[i * Quest.all.length ~/ quests.length]);
    }
    return rules;
  }
}
