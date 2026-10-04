import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/campaign/domain/sudoku_variant.dart';
import 'package:flutter_app/features/game/data/board_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// The block layout the game uses (BoardConfig) must match the layout the
/// boards were generated with. If they disagree, notes, candidates, conflict
/// detection and the drawn block borders are all wrong for that world.
String? _layoutError(List<int> solution, BoardConfig config) {
  final size = config.boardSize;
  final full = {for (var d = 1; d <= config.digits; d++) d};
  final rows = List.generate(size, (_) => <int>{});
  final cols = List.generate(size, (_) => <int>{});
  final blocks = List.generate(config.totalBlocks, (_) => <int>{});
  for (var r = 0; r < size; r++) {
    for (var c = 0; c < size; c++) {
      final v = solution[config.index(r, c)];
      rows[r].add(v);
      cols[c].add(v);
      blocks[config.blockOf(r, c)].add(v);
    }
  }
  if (rows.any((s) => !s.containsAll(full))) return 'row';
  if (cols.any((s) => !s.containsAll(full))) return 'column';
  if (blocks.any((s) => !s.containsAll(full))) return 'block';
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every playable campaign solution is valid under the game block layout', () async {
    final failures = <String>[];
    for (var level = 1; level <= CampaignStage.lastPlayableLevel; level++) {
      final config = SudokuVariant.fromLevel(level).config;
      final board = await BoardRepository.loadCampaignBoard(
        BoardRepository.campaignStageForLevel(level),
        BoardRepository.levelIndexInStage(level),
      );
      final error = _layoutError(board.solutionFlat, config);
      if (error != null) {
        failures.add('level $level (${config.boardSize}x${config.boardSize}, '
            'blocks ${config.subgridHeight} rows x ${config.subgridWidth} cols): invalid $error');
      }
    }
    expect(failures, isEmpty, reason: '${failures.length} levels\n${failures.take(5).join('\n')}');
  });

  test('block layouts are wide rectangles: 2x2, 2x3, 2x4 and 3x3', () {
    expect((BoardConfig.mini4.subgridHeight, BoardConfig.mini4.subgridWidth), (2, 2));
    expect((BoardConfig.mini6.subgridHeight, BoardConfig.mini6.subgridWidth), (2, 3));
    expect((BoardConfig.mini8.subgridHeight, BoardConfig.mini8.subgridWidth), (2, 4));
    expect((BoardConfig.normal9.subgridHeight, BoardConfig.normal9.subgridWidth), (3, 3));
  });
}
