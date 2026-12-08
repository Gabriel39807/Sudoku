import 'notification_plan.dart';
import '../../../l10n/catalog/catalog.dart';

/// The words of each notice. Kept apart so the languages can replace them.
class NoticeText {
  final String _title;

  String get title => tr(_title);
  final String body;
  const NoticeText(String title, this.body) : _title = title;
}

NoticeText noticeText(NoticeKind kind) => switch (kind) {
      NoticeKind.freeSpin => const NoticeText('¡Tu ruleta está lista!', 'Hay un giro gratis esperándote en Sugardoku.'),
      NoticeKind.dailyChallenge => const NoticeText('Nuevo desafío diario', 'Un sudoku fresquito para hoy. ¿Te animas?'),
      NoticeKind.streakRisk => const NoticeText('Tu racha está en riesgo', 'Juega una partida antes de que acabe el día.'),
    };
