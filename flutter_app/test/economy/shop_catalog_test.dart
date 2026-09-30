import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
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
      for (final c in [...ShopCatalog.consumables, ...ShopCatalog.streakShields]) {
        expect(c.tokenCost, greaterThan(0), reason: c.id);
        expect(c.quantity, greaterThan(0), reason: c.id);
      }
    });

    test('los packs son mas baratos por unidad que la compra suelta', () {
      final hint1 = ShopCatalog.consumables.firstWhere((c) => c.id == 'hint_1');
      final hint5 = ShopCatalog.consumables.firstWhere((c) => c.id == 'hint_5');
      expect(hint5.tokenCost / hint5.quantity, lessThan(hint1.tokenCost / hint1.quantity));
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

    test('el catalogo completo cuesta entre 25.000 y 40.000 gemas', () {
      final total = [...avatars, ...frames].fold<int>(0, (s, e) => s + e.gemCost);
      expect(total, inInclusiveRange(25000, 40000));
    });

    test('hay al menos 8 tipos de consumible distintos', () {
      // 'hint_1' y 'hint_5' son el mismo tipo: se quita el sufijo numerico.
      final types = [...ShopCatalog.consumables, ...ShopCatalog.streakShields]
          .map((c) => c.id.replaceAll(RegExp(r'_\d+$'), ''));
      expect(types.toSet().length, greaterThanOrEqualTo(8));
    });
  });
}
