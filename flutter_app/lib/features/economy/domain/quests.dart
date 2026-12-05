/// Feats that give a piece away. The hidden ones never say how they are done.
enum QuestType {
  easyWins,
  intermediateWins,
  hardWins,
  expertWins,
  evilWins,
  mythicWins,
  bosses,
  threeStars,
  lessons,
  nightWin,
  titleTaps,
}

class Quest {
  final QuestType type;
  final int target;
  final bool hidden;

  const Quest(this.type, this.target, {this.hidden = false});

  /// What the lock says. Hidden quests only hint at where to look.
  String get label => switch (type) {
        QuestType.easyWins => 'Gana $target en Fácil',
        QuestType.intermediateWins => 'Gana $target en Intermedio',
        QuestType.hardWins => 'Gana $target en Difícil',
        QuestType.expertWins => 'Gana $target en Experto',
        QuestType.evilWins => 'Gana $target en Malvado',
        QuestType.mythicWins => 'Gana $target en Mítico',
        QuestType.bosses => hidden
            ? '??? de la campaña'
            : target == 1
                ? 'Vence 1 jefe'
                : 'Vence $target jefes',
        QuestType.threeStars => '??? de la campaña',
        QuestType.lessons => '??? de la Academia',
        QuestType.nightWin || QuestType.titleTaps => '???',
      };

  static const all = <Quest>[
    Quest(QuestType.easyWins, 10),
    Quest(QuestType.bosses, 1),
    Quest(QuestType.lessons, 3, hidden: true),
    Quest(QuestType.intermediateWins, 10),
    Quest(QuestType.threeStars, 10, hidden: true),
    Quest(QuestType.easyWins, 30),
    Quest(QuestType.titleTaps, 7, hidden: true),
    Quest(QuestType.hardWins, 5),
    Quest(QuestType.bosses, 3),
    Quest(QuestType.lessons, 6, hidden: true),
    Quest(QuestType.intermediateWins, 30),
    Quest(QuestType.nightWin, 1, hidden: true),
    Quest(QuestType.expertWins, 3),
    Quest(QuestType.bosses, 6, hidden: true),
    Quest(QuestType.hardWins, 20),
    Quest(QuestType.threeStars, 30, hidden: true),
    Quest(QuestType.evilWins, 1),
    Quest(QuestType.lessons, 10, hidden: true),
    Quest(QuestType.expertWins, 10),
    Quest(QuestType.bosses, 10, hidden: true),
    Quest(QuestType.evilWins, 5),
    Quest(QuestType.threeStars, 60, hidden: true),
    Quest(QuestType.mythicWins, 1),
  ];
}

/// Where the player stands on what quests count.
class QuestProgress {
  final Map<QuestType, int> values;
  const QuestProgress([this.values = const {}]);

  bool done(Quest quest) => (values[quest.type] ?? 0) >= quest.target;
}
