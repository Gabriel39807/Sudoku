import '../../../ui/currency/currency_assets.dart';
import '../../../ui/currency/currency_type.dart';
import '../domain/shop_catalog.dart';
import '../domain/wallet.dart';
import '../../../l10n/l10n.dart';

/// Player-visible feedback texts of the shop (pure, so they can be tested).
class ShopMessages {
  ShopMessages._();

  static String _units(ShopConsumable item) =>
      item.quantity == 1 ? item.type.label : item.type.pluralLabel;

  /// Shown after a successful purchase. [newCount] is the stock after buying.
  static String purchased(ShopConsumable item, int newCount) =>
      currentL10n.economyTienes(item.quantity, _units(item), newCount, item.type.cap);

  /// Shown when the wallet cannot pay [item].
  static String insufficientFunds(ShopConsumable item, Wallet wallet) {
    final balance = item.currency == CurrencyType.gems ? wallet.gems : wallet.tokens;
    final missing = item.price - balance;
    return  currentL10n.economyTeFaltanParaComprar(missing, CurrencyAssets.labelFor(item.currency), item.type.label);
  }

  /// Shown when [item] does not fit in the inventory.
  static String inventoryFull(ShopConsumable item, Wallet wallet) {
    final count = wallet.countOf(item.type);
    final cap = item.type.cap;
    if (count >= cap) return  currentL10n.economyYaTienesElMaximo(item.type.pluralLabel, count, cap);
    return  currentL10n.economyNoHayEspacioPara(item.quantity, _units(item), count, cap);
  }

  static String packPurchased(ShopPack pack) => currentL10n.economyAnadidoATuInventario(pack.name);

  /// Why [pack] cannot be bought.
  static String packRefused(ShopPack pack, Wallet wallet) {
    for (final MapEntry(key: type, value: amount) in pack.contents.entries) {
      final count = wallet.countOf(type);
      if (count + amount > type.cap) {
        return  currentL10n.economyNoHayEspacioPara2(pack.name, count, type.cap, type.pluralLabel);
      }
    }
    final balance = pack.currency == CurrencyType.gems ? wallet.gems : wallet.tokens;
    return  currentL10n.economyTeFaltanParaComprar2(pack.price - balance, CurrencyAssets.labelFor(pack.currency), pack.name);
  }

}
