enum LessonCategory {
  beginner,
  intermediate,
  advanced,
  expert,
  master;

  String get label {
    switch (this) {
      case LessonCategory.beginner:
        return 'Principiante';
      case LessonCategory.intermediate:
        return 'Intermedio';
      case LessonCategory.advanced:
        return 'Avanzado';
      case LessonCategory.expert:
        return 'Experto';
      case LessonCategory.master:
        return 'Maestro';
    }
  }

  String get iconName {
    switch (this) {
      case LessonCategory.beginner:
        return 'stars';
      case LessonCategory.intermediate:
        return 'auto_awesome';
      case LessonCategory.advanced:
        return 'psychology';
      case LessonCategory.expert:
        return 'bolt';
      case LessonCategory.master:
        return 'military_tech';
    }
  }

  int get color {
    switch (this) {
      case LessonCategory.beginner:
        return 0xFF66BB6A;
      case LessonCategory.intermediate:
        return 0xFF42A5F5;
      case LessonCategory.advanced:
        return 0xFFAB47BC;
      case LessonCategory.expert:
        return 0xFFFF7043;
      case LessonCategory.master:
        return 0xFFFFD600;
    }
  }

  int get xpReward {
    switch (this) {
      case LessonCategory.beginner:
        return 25;
      case LessonCategory.intermediate:
        return 50;
      case LessonCategory.advanced:
        return 100;
      case LessonCategory.expert:
        return 200;
      case LessonCategory.master:
        return 500;
    }
  }
}
