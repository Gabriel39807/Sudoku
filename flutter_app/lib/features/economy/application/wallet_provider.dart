import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/consumable_purchase.dart';
import '../domain/consumable_type.dart';
import '../domain/shop_catalog.dart';
import '../domain/wallet.dart';
import '../data/wallet_storage.dart';

class WalletNotifier extends Notifier<Wallet> {
  late Future<void> _ready;

  /// Completes when the saved wallet has been read. Every mutating method waits
  /// for it, so a change made right after startup is not overwritten by the load.
  Future<void> get ready => _ready;

  @override
  Wallet build() {
    _ready = _load();
    return const Wallet();
  }

  Future<void> _load() async {
    state = await WalletStorage.load();
  }

  Future<void> reload() async {
    state = await WalletStorage.load();
  }

  Future<void> addGems(int amount) async {
    await _ready;
    state = state.copyWith(gems: state.gems + amount);
    await WalletStorage.save(state);
  }

  Future<void> addTokens(int amount) async {
    await _ready;
    state = state.copyWith(tokens: state.tokens + amount);
    await WalletStorage.save(state);
  }

  Future<bool> spendGems(int amount) async {
    await _ready;
    if (state.gems < amount) return false;
    state = state.copyWith(gems: state.gems - amount);
    await WalletStorage.save(state);
    return true;
  }

  Future<bool> spendTokens(int amount) async {
    await _ready;
    if (state.tokens < amount) return false;
    state = state.copyWith(tokens: state.tokens - amount);
    await WalletStorage.save(state);
    return true;
  }

  // ── Consumables ─────────────────────────────────────────────────────────

  /// Buys a shop offer, paying with the currency the offer uses.
  /// Nothing is charged unless the outcome is [PurchaseOutcome.success].
  Future<PurchaseOutcome> buyConsumable(ShopConsumable item) async {
    await _ready;
    final outcome = ConsumablePurchase.check(state, item);
    if (outcome != PurchaseOutcome.success) return outcome;
    state = ConsumablePurchase.apply(state, item);
    await WalletStorage.save(state);
    return outcome;
  }

  /// Buys a whole pack. Nothing is charged unless the outcome is success.
  Future<PurchaseOutcome> buyPack(ShopPack pack) async {
    await _ready;
    final outcome = ConsumablePurchase.checkPack(state, pack);
    if (outcome != PurchaseOutcome.success) return outcome;
    state = ConsumablePurchase.applyPack(state, pack);
    await WalletStorage.save(state);
    return outcome;
  }

  /// Grants [amount] units of [type] (for example as a reward). The inventory
  /// never goes above the cap of the type: extra units are dropped.
  /// Returns how many units were actually added.
  Future<int> addConsumable(ConsumableType type, int amount) async {
    await _ready;
    if (amount <= 0) return 0;
    final space = ConsumablePurchase.space(state, type);
    final actual = amount > space ? space : amount;
    if (actual == 0) return 0;
    state = state.withConsumable(type, state.countOf(type) + actual);
    await WalletStorage.save(state);
    return actual;
  }

  /// Uses one unit of [type]. Returns false when none is left.
  Future<bool> consumeConsumable(ConsumableType type) async {
    await _ready;
    final current = state.countOf(type);
    if (current <= 0) return false;
    state = state.withConsumable(type, current - 1);
    await WalletStorage.save(state);
    return true;
  }

  Future<void> addHints(int amount) => addConsumable(ConsumableType.hint, amount);
  Future<bool> consumeHint() => consumeConsumable(ConsumableType.hint);

  Future<void> addAdvancedNotes(int amount) => addConsumable(ConsumableType.advancedNote, amount);
  Future<bool> consumeAdvancedNote() => consumeConsumable(ConsumableType.advancedNote);

  Future<void> addStreakShield(int amount) => addConsumable(ConsumableType.streakShield, amount);
  Future<bool> consumeStreakShield() => consumeConsumable(ConsumableType.streakShield);

  // ── Premium cosmetics ───────────────────────────────────────────────────

  Future<bool> ownsPremiumCosmetic(String id) async {
    return state.ownedPremiumCosmetics.contains(id);
  }

  Future<bool> buyPremiumCosmetic(String id, int cost) async {
    await _ready;
    if (state.gems < cost) return false;
    if (state.ownedPremiumCosmetics.contains(id)) return false;
    state = state.copyWith(
      gems: state.gems - cost,
      ownedPremiumCosmetics: [...state.ownedPremiumCosmetics, id],
    );
    await WalletStorage.save(state);
    return true;
  }
}

final walletProvider = NotifierProvider<WalletNotifier, Wallet>(
  WalletNotifier.new,
);
