import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/ui/currency/currency_type.dart';
import 'package:flutter_test/flutter_test.dart';

const _order = ['common', 'rare', 'epic', 'legendary', 'mythic'];

Map<String, List<int>> _byRarity(List<ShopAvatar> items) {
  final m = <String, List<int>>{};
  for (final i in items) {
    m.putIfAbsent(i.rarity, () => []).add(i.gemCost);
  }
  return m;
}

double _mean(List<int> v) => v.reduce((a, b) => a + b) / v.length;

void main() {
  final avatars = ShopCatalog.premiumAvatars;
  final frames = ShopCatalog.premiumAvatarFrames;

  group('Catalogo de tienda (funcionamiento actual)', () {
    test('los IDs son unicos', () {
      final ids = [...avatars, ...frames].map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('todos los precios son positivos y las rarezas conocidas', () {
      for (final i in [...avatars, ...frames]) {
        expect(i.gemCost, greaterThan(0), reason: i.id);
        expect(_order, contains(i.rarity), reason: i.id);
      }
    });

    for (final entry in {'avatares': avatars, 'marcos': frames}.entries) {
      test('el precio sube con la rareza (${entry.key})', () {
        final d = _byRarity(entry.value);
        for (var k = 0; k < _order.length - 1; k++) {
          final lo = d[_order[k]], hi = d[_order[k + 1]];
          if (lo == null || hi == null) continue;
          final loMax = lo.reduce((a, b) => a > b ? a : b);
          final hiMin = hi.reduce((a, b) => a < b ? a : b);
          expect(loMax, lessThan(hiMin), reason: '${_order[k]} vs ${_order[k + 1]}');
        }
      });
    }

    test('los consumibles tienen precio y cantidad positivos', () {
      // Un consumible se paga con fichas O con gemas (spec 5.3), por eso se
      // comprueba `price` y no solo `tokenCost`.
      for (final c in ShopCatalog.allConsumables) {
        expect(c.price, greaterThan(0), reason: c.id);
        expect(c.quantity, greaterThan(0), reason: c.id);
      }
    });

    test('los packs son mas baratos por unidad que la compra suelta', () {
      final hint1 = ShopCatalog.consumables.firstWhere((c) => c.id == 'hint_1');
      final hint5 = ShopCatalog.consumables.firstWhere((c) => c.id == 'hint_5');
      expect(hint5.price / hint5.quantity, lessThan(hint1.price / hint1.quantity));
    });
  });

  group('Catalogo de tienda (objetivo de diseno)', () {
    test('un marco cuesta entre 1.0x y 2.0x el avatar de su misma rareza', () {
      final a = _byRarity(avatars), f = _byRarity(frames);
      for (final r in _order) {
        if (a[r] == null || f[r] == null) continue;
        final ratio = _mean(f[r]!) / _mean(a[r]!);
        expect(ratio, inInclusiveRange(1.0, 2.0), reason: '$r: ${ratio.toStringAsFixed(1)}x');
      }
    });

    test('el catalogo completo cuesta entre 25.000 y 200.000 gemas', () {
      final total = [...avatars, ...frames].fold<int>(0, (s, e) => s + e.gemCost);
      expect(total, inInclusiveRange(25000, 200000));
    });

    test('hay al menos 8 tipos de consumible distintos', () {
      // 'hint_1' y 'hint_5' son el mismo tipo: se quita el sufijo numerico.
      final types = ShopCatalog.allConsumables
          .map((c) => c.id.replaceAll(RegExp(r'_\d+$'), ''));
      expect(types.toSet().length, greaterThanOrEqualTo(8));
    });
  });

  group('Consumibles (spec 5.3)', () {
    ShopConsumable byId(String id) =>
        ShopCatalog.allConsumables.firstWhere((c) => c.id == id);

    test('cada oferta se paga con una sola moneda', () {
      for (final c in ShopCatalog.allConsumables) {
        expect((c.tokenCost == null) != (c.gemCost == null), isTrue, reason: c.id);
        expect(c.currency, c.gemCost != null ? CurrencyType.gems : CurrencyType.tokens,
            reason: c.id);
      }
    });

    test('precios y cantidades en fichas', () {
      final expected = {
        'hint_1': [8, 1],
        'hint_5': [32, 5],
        'hint_15': [90, 15],
        'adv_note_1': [3, 1],
        'adv_note_10': [24, 10],
        'streak_shield': [60, 1],
        'streak_shield_3': [150, 3],
        'error_check': [6, 1],
        'eagle_eye': [4, 1],
      };
      for (final e in expected.entries) {
        final c = byId(e.key);
        expect(c.tokenCost, e.value[0], reason: e.key);
        expect(c.gemCost, isNull, reason: e.key);
        expect(c.quantity, e.value[1], reason: e.key);
      }
    });

    test('precios y cantidades en gemas', () {
      final expected = {
        'error_shield': 12,
        'time_freeze': 10,
        'revive': 25,
      };
      for (final e in expected.entries) {
        final c = byId(e.key);
        expect(c.gemCost, e.value, reason: e.key);
        expect(c.tokenCost, isNull, reason: e.key);
        expect(c.quantity, 1, reason: e.key);
      }
    });

    test('cada tipo de consumible tiene al menos una oferta', () {
      for (final t in ConsumableType.values) {
        expect(ShopCatalog.allConsumables.where((c) => c.type == t), isNotEmpty,
            reason: t.name);
      }
    });

    test('ninguna oferta supera el tope de su tipo', () {
      for (final c in ShopCatalog.allConsumables) {
        expect(c.quantity, lessThanOrEqualTo(c.type.cap), reason: c.id);
      }
    });

    test('los IDs de consumibles son unicos', () {
      final ids = ShopCatalog.allConsumables.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('nombre y descripcion en espanol para cada oferta', () {
      for (final c in ShopCatalog.allConsumables) {
        expect(c.name, isNotEmpty, reason: c.id);
        expect(c.description, isNotEmpty, reason: c.id);
      }
      expect(byId('error_check').name, 'Revisar errores');
      expect(byId('eagle_eye').name, 'Ojo de águila');
      expect(byId('error_shield').name, 'Escudo de error');
      expect(byId('time_freeze').name, 'Congelar tiempo');
      expect(byId('revive').name, 'Revivir');
    });

    test('los packs son mas baratos por unidad que la compra suelta', () {
      for (final t in ConsumableType.values) {
        final offers = ShopCatalog.allConsumables.where((c) => c.type == t).toList();
        final single = offers.firstWhere((c) => c.quantity == 1);
        for (final pack in offers.where((c) => c.quantity > 1)) {
          expect(pack.price / pack.quantity, lessThan(single.price), reason: pack.id);
        }
      }
    });

    test('offersFor devuelve las ofertas de un tipo ordenadas por cantidad', () {
      final hints = ShopCatalog.offersFor(ConsumableType.hint);
      expect(hints.map((c) => c.quantity), [1, 5, 15]);
    });
  });
}
