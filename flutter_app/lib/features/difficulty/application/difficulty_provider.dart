import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../game/data/board_repository.dart';
import '../../stats/application/stats_provider.dart';
import '../../unlock/application/unlock_service.dart';
import '../domain/difficulty_model.dart';
import '../../../l10n/catalog/catalog.dart';

const _subtitleMap = {
  'easy': 'Aprendiz',
  'intermediate': 'Intermedio',
  'hard': 'Avanzado',
  'expert': 'Experto',
  'evil': 'Caos',
  'mythic': 'Legendario',
};

final difficultyProvider = FutureProvider<List<DifficultyModel>>((ref) async {
  final stats = await ref.watch(statsProvider.future);
  return [
    DifficultyModel(
      id: 'easy',
      name: tr('FÁCIL'),
      subtitle: _subtitleMap['easy']!,
      description: 'Learn the basics',
      state: DifficultyState.unlocked,
      totalCount: BoardRepository.boardCount['easy']!,
      completedCount: stats.playedBoardsByDifficulty['easy'] ?? 0,
    ),
    DifficultyModel(
      id: 'intermediate',
      name: tr('INTERMEDIO'),
      subtitle: _subtitleMap['intermediate']!,
      description: 'Think ahead',
      state: DifficultyState.unlocked,
      totalCount: BoardRepository.boardCount['intermediate']!,
      completedCount: stats.playedBoardsByDifficulty['intermediate'] ?? 0,
    ),
    DifficultyModel(
      id: 'hard',
      name: tr('DIFÍCIL'),
      subtitle: _subtitleMap['hard']!,
      description: 'Advanced logic',
      state: DifficultyState.unlocked,
      totalCount: BoardRepository.boardCount['hard']!,
      completedCount: stats.playedBoardsByDifficulty['hard'] ?? 0,
    ),
    DifficultyModel(
      id: 'expert',
      name: tr('EXPERTO'),
      subtitle: _subtitleMap['expert']!,
      description: 'Master challenge',
      state: UnlockService.isUnlocked('expert', stats)
          ? DifficultyState.unlocked
          : DifficultyState.locked,
      unlockRequirement: _progressText(stats, 'expert'),
      totalCount: BoardRepository.boardCount['expert']!,
      completedCount: stats.playedBoardsByDifficulty['expert'] ?? 0,
    ),
    DifficultyModel(
      id: 'evil',
      name: tr('MALVADO'),
      subtitle: _subtitleMap['evil']!,
      description: 'Pure pain',
      state: UnlockService.isUnlocked('evil', stats)
          ? DifficultyState.unlocked
          : DifficultyState.locked,
      unlockRequirement: _progressText(stats, 'evil'),
      totalCount: BoardRepository.boardCount['evil']!,
      completedCount: stats.playedBoardsByDifficulty['evil'] ?? 0,
    ),
    DifficultyModel(
      id: 'mythic',
      name: tr('MÍTICO'),
      subtitle: UnlockService.isUnlocked('mythic', stats) ? 'Legendario' : tr('?????'),
      description: 'Legendary challenge',
      state: UnlockService.isUnlocked('mythic', stats)
          ? DifficultyState.unlocked
          : DifficultyState.hidden,
      unlockRequirement: _progressText(stats, 'mythic'),
      totalCount: BoardRepository.boardCount['mythic']!,
      completedCount: stats.playedBoardsByDifficulty['mythic'] ?? 0,
    ),
  ];
});

String _progressText(dynamic stats, String difficulty) {
  final progress = stats.unlockProgress[difficulty];
  if (progress == null) return tr('Bloqueado');
  return '${progress.current} / ${progress.required} — ${tr(_subtitleMap[progress.sourceDifficulty] ?? progress.sourceDifficulty)}';
}
