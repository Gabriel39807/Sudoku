import '../../../shared/rarity.dart';
import '../../../l10n/catalog/catalog.dart';

/// What a special goal counts. All of them only ever grow.
enum SpecialMetric {
  streakDays,
  wins,
  perfectWins,
  easyWins,
  intermediateWins,
  hardWins,
  expertWins,
  evilWins,
  mythicWins,
  level,
}

/// A feat that pays one exclusive piece in every section. They are never sold,
/// dropped by chests or given by level.
class SpecialGoal {
  final String id;
  final String _title;
  String get title => tr(_title);
  final SpecialMetric metric;
  final int target;
  final Rarity rarity;

  const SpecialGoal(this.id, String title, this.metric, this.target, this.rarity) : _title = title;

  String get requirement => switch (metric) {
        SpecialMetric.streakDays => trf('Racha de {target} días', {'target': target}),
        SpecialMetric.wins => trf('Gana {target} partidas', {'target': target}),
        SpecialMetric.perfectWins => trf('{target} victorias perfectas', {'target': target}),
        SpecialMetric.easyWins => trf('Gana {target} en Easy', {'target': target}),
        SpecialMetric.intermediateWins => trf('Gana {target} en Intermediate', {'target': target}),
        SpecialMetric.hardWins => trf('Gana {target} en Hard', {'target': target}),
        SpecialMetric.expertWins => trf('Gana {target} en Expert', {'target': target}),
        SpecialMetric.evilWins => trf('Gana {target} en Evil', {'target': target}),
        SpecialMetric.mythicWins => trf('Gana {target} en Mythic', {'target': target}),
        SpecialMetric.level => trf('Llega al nivel {target}', {'target': target}),
      };
}

class SpecialRewards {
  SpecialRewards._();

  static const goals = <SpecialGoal>[
    SpecialGoal('streak7', 'Semana de Fuego', SpecialMetric.streakDays, 7, Rarity.rare),
    SpecialGoal('streak30', 'Mes Imparable', SpecialMetric.streakDays, 30, Rarity.epic),
    SpecialGoal('streak100', 'Cien Días', SpecialMetric.streakDays, 100, Rarity.legendary),
    SpecialGoal('streak365', 'Un Año Entero', SpecialMetric.streakDays, 365, Rarity.mythic),
    SpecialGoal('streak14', 'Fulgor Dorado', SpecialMetric.streakDays, 14, Rarity.epic),
    SpecialGoal('streak60', 'Sol Dorado', SpecialMetric.streakDays, 60, Rarity.legendary),
    SpecialGoal('streak180', 'Corona Dorada', SpecialMetric.streakDays, 180, Rarity.mythic),
    SpecialGoal('streak500', 'Eternidad Dorada', SpecialMetric.streakDays, 500, Rarity.mythic),
    SpecialGoal('easy100', 'Maestro Sereno', SpecialMetric.easyWins, 100, Rarity.epic),
    SpecialGoal('inter100', 'Mente Ágil', SpecialMetric.intermediateWins, 100, Rarity.epic),
    SpecialGoal('hard50', 'Corazón de Acero', SpecialMetric.hardWins, 50, Rarity.legendary),
    SpecialGoal('expert50', 'Gran Experto', SpecialMetric.expertWins, 50, Rarity.legendary),
    SpecialGoal('evil25', 'Domador del Mal', SpecialMetric.evilWins, 25, Rarity.mythic),
    SpecialGoal('mythic10', 'Leyenda Mítica', SpecialMetric.mythicWins, 10, Rarity.mythic),
    SpecialGoal('wins500', 'Quinientas Victorias', SpecialMetric.wins, 500, Rarity.legendary),
    SpecialGoal('perfect100', 'Perfección Pura', SpecialMetric.perfectWins, 100, Rarity.mythic),
  ];

  /// The biggest feats: each pays a mythic avatar frame and board frame.
  static const trophies = <SpecialGoal>[
    SpecialGoal('easy1000', 'Mil Calmas', SpecialMetric.easyWins, 1000, Rarity.mythic),
    SpecialGoal('inter500', 'Torbellino', SpecialMetric.intermediateWins, 500, Rarity.mythic),
    SpecialGoal('hard300', 'Titán', SpecialMetric.hardWins, 300, Rarity.mythic),
    SpecialGoal('expert200', 'Archimaestro', SpecialMetric.expertWins, 200, Rarity.mythic),
    SpecialGoal('evil100', 'Señor del Abismo', SpecialMetric.evilWins, 100, Rarity.mythic),
    SpecialGoal('mythic50', 'Divinidad', SpecialMetric.mythicWins, 50, Rarity.mythic),
    SpecialGoal('wins1000', 'Mil Coronas', SpecialMetric.wins, 1000, Rarity.mythic),
    SpecialGoal('level50', 'Medio Camino', SpecialMetric.level, 50, Rarity.mythic),
    SpecialGoal('level100', 'Centenario', SpecialMetric.level, 100, Rarity.mythic),
    SpecialGoal('level150', 'Eterno', SpecialMetric.level, 150, Rarity.mythic),
  ];

  static SpecialGoal byId(String id) => [...goals, ...trophies].firstWhere((g) => g.id == id);
}

/// Where the player stands on every goal.
class SpecialProgress {
  final int bestStreak;
  final int wins;
  final int perfectWins;
  final Map<String, int> winsByDifficulty;
  final int level;

  const SpecialProgress({
    this.bestStreak = 0,
    this.wins = 0,
    this.perfectWins = 0,
    this.winsByDifficulty = const {},
    this.level = 1,
  });

  int valueOf(SpecialMetric metric) => switch (metric) {
        SpecialMetric.streakDays => bestStreak,
        SpecialMetric.wins => wins,
        SpecialMetric.perfectWins => perfectWins,
        SpecialMetric.easyWins => winsByDifficulty['easy'] ?? 0,
        SpecialMetric.intermediateWins => winsByDifficulty['intermediate'] ?? 0,
        SpecialMetric.hardWins => winsByDifficulty['hard'] ?? 0,
        SpecialMetric.expertWins => winsByDifficulty['expert'] ?? 0,
        SpecialMetric.evilWins => winsByDifficulty['evil'] ?? 0,
        SpecialMetric.mythicWins => winsByDifficulty['mythic'] ?? 0,
        SpecialMetric.level => level,
      };

  bool earned(String goalId) {
    final goal = SpecialRewards.byId(goalId);
    return valueOf(goal.metric) >= goal.target;
  }
}
