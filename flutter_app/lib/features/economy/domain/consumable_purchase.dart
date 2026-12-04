import '../../../ui/currency/currency_type.dart';
import 'consumable_type.dart';
import 'shop_catalog.dart';
import 'wallet.dart';

/// Result of trying to buy a consumable offer.
enum PurchaseOutcome {
  success,

  /// The wallet does not hold enough of the currency the offer is paid with.
  insufficientFunds,

  /// The purchase would take the inventory above the cap of that consumable.
  /// Buying is refused (not clamped) so the player never pays for units that
  /// would be thrown away.
  inventoryFull,
}

/// Pure purchase rules for consumables; the notifier persists the result.
class ConsumablePurchase {
  ConsumablePurchase._();

  /// Free slots left for [type] (never negative).
  static int space(Wallet wallet, ConsumableType type) {
    final free = type.cap - wallet.countOf(type);
    return free < 0 ? 0 : free;
  }

  /// Whether [item] can be bought now. The cap is checked first because a
  /// full inventory is the more useful thing to tell the player.
  static PurchaseOutcome check(Wallet wallet, ShopConsumable item) {
    if (item.quantity > space(wallet, item.type)) return PurchaseOutcome.inventoryFull;
    final balance = item.currency == CurrencyType.gems ? wallet.gems : wallet.tokens;
    if (balance < item.price) return PurchaseOutcome.insufficientFunds;
    return PurchaseOutcome.success;
  }

  /// Whether the whole [pack] can be bought now: every part must fit.
  static PurchaseOutcome checkPack(Wallet wallet, ShopPack pack) {
    for (final MapEntry(key: type, value: amount) in pack.contents.entries) {
      if (amount > space(wallet, type)) return PurchaseOutcome.inventoryFull;
    }
    final balance = pack.currency == CurrencyType.gems ? wallet.gems : wallet.tokens;
    if (balance < pack.price) return PurchaseOutcome.insufficientFunds;
    return PurchaseOutcome.success;
  }

  /// Wallet after buying [pack]. Call only when [checkPack] returned success.
  static Wallet applyPack(Wallet wallet, ShopPack pack) {
    var result = pack.currency == CurrencyType.gems
        ? wallet.copyWith(gems: wallet.gems - pack.price)
        : wallet.copyWith(tokens: wallet.tokens - pack.price);
    for (final MapEntry(key: type, value: amount) in pack.contents.entries) {
      result = result.withConsumable(type, result.countOf(type) + amount);
    }
    return result;
  }

  /// Wallet after buying [item]. Call only when [check] returned success.
  static Wallet apply(Wallet wallet, ShopConsumable item) {
    final paid = item.currency == CurrencyType.gems
        ? wallet.copyWith(gems: wallet.gems - item.price)
        : wallet.copyWith(tokens: wallet.tokens - item.price);
    return paid.withConsumable(item.type, paid.countOf(item.type) + item.quantity);
  }
}
