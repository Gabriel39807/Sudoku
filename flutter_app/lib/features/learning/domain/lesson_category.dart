import '../../../l10n/catalog/catalog.dart';
enum LessonCategory {
  beginner,
  intermediate,
  advanced,
  expert,
  master;

  String get label {
    switch (this) {
      case LessonCategory.beginner:
        return tr('Principiante');
      case LessonCategory.intermediate:
        return tr('Intermedio');
      case LessonCategory.advanced:
        return tr('Avanzado');
      case LessonCategory.expert:
        return tr('Experto');
      case LessonCategory.master:
        return tr('Maestro');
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
        return 0xFF3DCB4F;
      case LessonCategory.intermediate:
        return 0xFF2EA8FF;
      case LessonCategory.advanced:
        return 0xFF8E5BFF;
      case LessonCategory.expert:
        return 0xFFFF9F1C;
      case LessonCategory.master:
        return 0xFFFF4FA3;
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
