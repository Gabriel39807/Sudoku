import '../../../l10n/catalog/catalog.dart';
import '../../../shared/rarity.dart';
import '../../economy/domain/economy_config.dart';
import '../../wheel/domain/wheel_reward.dart';

typedef Odd = ({String prize, double percent});

/// Chance of a cosmetic in one kind of chest, and of each rarity when it hits.
typedef ChestOdd = ({String chest, int chance, List<Odd> rarities});

/// Read from the table the wheel draws from, so it cannot fall out of date.
List<Odd> wheelOdds() => [
      for (final segment in wheelSegments)
        (
          prize: _prizeName(segment.reward),
          percent: segment.weight / totalWeight * 100,
        ),
    ];

String _prizeName(WheelReward reward) => switch (reward.kind) {
      WheelPrizeKind.tokens => trf('{amount} Fichas', {'amount': reward.amount}),
      WheelPrizeKind.doubleNext => trf('{label} en el siguiente giro', {'label': reward.label}),
      WheelPrizeKind.freeSpin => reward.label,
      WheelPrizeKind.tryAgain => tr('Sin premio'),
      _ => '${reward.amount} ${reward.label}',
    };

Map<String, String> get _chestNames => {
      'world': tr('Cofre del mundo'),
      'boss': tr('Cofre de jefe'),
      'completion': tr('Cofre de la corona'),
    };

List<ChestOdd> chestOdds() => [
      for (final MapEntry(:key, :value) in EconomyConfig.chestCosmeticOdds.entries)
        (
          chest: _chestNames[key] ?? key,
          chance: value.chancePercent,
          rarities: [
            for (final weight in value.rarityWeights.entries)
              (
                prize: Rarity.fromName(weight.key).label,
                percent: weight.value / value.rarityWeights.values.fold(0, (a, b) => a + b) * 100,
              ),
          ],
        ),
    ];
