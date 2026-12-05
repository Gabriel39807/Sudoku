import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/fog_rule.dart';
import '../../domain/game_state.dart';
import '../../application/game_provider.dart';
import '../../../cosmetics/application/cosmetics_provider.dart';
import '../../../cosmetics/application/cosmetic_inventory_provider.dart';
import '../../../cosmetics/domain/frame_skin.dart';
import '../../../settings/application/settings_provider.dart';
import '../../../settings/domain/settings_model.dart';
import '../../../campaign/domain/sudoku_variant.dart';
import 'completion_burst.dart';
import 'gem_frame.dart';
import '../../../cosmetics/domain/background_catalog.dart';
import '../../../cosmetics/presentation/widgets/board_backdrop.dart';
import '../../../../shared/widgets/candy.dart';

class SudokuBoardWidget extends ConsumerStatefulWidget {
  /// Fog (boss mechanic): hides what the player filled outside the row, column
  /// and block of the selected cell (see [FogRule]).
  final bool fog;

  const SudokuBoardWidget({super.key, this.fog = false});

  /// The square that holds background, frame and grid.
  static const canvasKey = ValueKey('sudoku_board_canvas');

  /// The square of cells inside the frame.
  static const gridKey = ValueKey('sudoku_board_grid');

  /// Width of the image frames' inner window, as a fraction of their side.
  static const imageFrameInset = 80.0 / 1024.0;

  /// Side of the whole board and of the grid inside it, for a [slot] of the
  /// screen layout.
  static ({double canvas, double grid}) fitBoard({
    required double shortestSide,
    required Size slot,
    required bool drawnFrame,
  }) {
    // Extra room around the grid for premium frames and ornaments.
    const decorationPadding = 32.0;
    final base = (shortestSide * 0.95).clamp(240.0, 720.0);
    final idealCanvas = base + 2 * decorationPadding;
    // The canvas never exceeds the slot.
    final canvas = [idealCanvas, slot.width, slot.height].reduce(math.min);
    if (drawnFrame) {
      return (canvas: canvas, grid: canvas * (1 - 2 * GemFrameStyle.inset));
    }
    final idealGrid = base * (1 - 2 * imageFrameInset);
    // On a smaller slot a tablet shrinks grid and frame together, so the
    // decoration stays visible; a phone keeps the cells as big as it can.
    final grid = shortestSide >= 600
        ? canvas * idealGrid / idealCanvas
        : math.min(idealGrid, canvas * (1 - 2 * imageFrameInset));
    return (canvas: canvas, grid: grid);
  }

  @override
  ConsumerState<SudokuBoardWidget> createState() => _SudokuBoardWidgetState();
}

class _SudokuBoardWidgetState extends ConsumerState<SudokuBoardWidget>
    with TickerProviderStateMixin {
  AnimationController? _glowController;
  int _glowRow = -1;
  int _glowCol = -1;
  int _glowBlock = -1;
  StreamSubscription<int>? _rowSub;
  StreamSubscription<int>? _colSub;
  StreamSubscription<int>? _blockSub;

  /// Fireworks still burning, as cell indexes of the board.
  final _bursts = <({int id, List<int> cells, Color color, bool big})>[];
  int _nextBurst = 0;

  void _burst(List<int> cells, Color color, {bool big = true}) {
    if (!mounted || !ref.read(settingsProvider).boardAnimations) return;
    setState(() => _bursts.add((id: _nextBurst++, cells: cells, color: color, big: big)));
  }

  /// A single correct number gets a small spark of its own.
  void _sparkNewNumber(GameState? before, GameState after) {
    if (before == null || before.session?.boardId != after.session?.boardId) return;
    final size = after.board.length;
    if (before.board.length != size) return;
    final placed = <int>[
      for (var r = 0; r < size; r++)
        for (var c = 0; c < size; c++)
          if (before.board[r][c].value == 0 && after.board[r][c].value != 0 && !after.board[r][c].isError) r * size + c,
    ];
    // Several at once is an autocomplete or a restored game.
    if (placed.length == 1) _burst(placed, CandyColors.gold, big: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(gameProvider.notifier);
      BoardConfig config() => ref.read(gameProvider).session?.config ?? BoardConfig.normal9;
      _rowSub = notifier.rowCompleted.listen((r) {
        _triggerGlow(row: r);
        final n = config().boardSize;
        _burst([for (var c = 0; c < n; c++) r * n + c], CandyColors.green);
      });
      _colSub = notifier.colCompleted.listen((c) {
        _triggerGlow(col: c);
        final n = config().boardSize;
        _burst([for (var r = 0; r < n; r++) r * n + c], CandyColors.blue);
      });
      _blockSub = notifier.blockCompleted.listen((b) {
        _triggerGlow(block: b);
        final cfg = config();
        final top = (b ~/ cfg.blocksPerRow) * cfg.subgridHeight;
        final left = (b % cfg.blocksPerRow) * cfg.subgridWidth;
        _burst([
          for (var r = top; r < top + cfg.subgridHeight; r++)
            for (var c = left; c < left + cfg.subgridWidth; c++) r * cfg.boardSize + c,
        ], CandyColors.pink);
      });
    });
  }

  @override
  void dispose() {
    _rowSub?.cancel();
    _colSub?.cancel();
    _blockSub?.cancel();
    _glowController?.dispose();
    super.dispose();
  }

  void _triggerGlow({int? row, int? col, int? block}) {
    if (!ref.read(settingsProvider).boardAnimations) return;
    _glowController?.dispose();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    setState(() {
      _glowRow = row ?? -1;
      _glowCol = col ?? -1;
      _glowBlock = block ?? -1;
    });
    _glowController!.forward().then((_) {
      if (mounted)
        setState(() {
          _glowRow = -1;
          _glowCol = -1;
          _glowBlock = -1;
        });
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameState>(gameProvider, _sparkNewNumber);
    final state = ref.watch(gameProvider);
    final config = state.session?.config ?? BoardConfig.normal9;
    final size = config.boardSize;
    final cosmetics = ref.watch(cosmeticsProvider);
    final inventory = ref.watch(cosmeticInventoryProvider);
    final settings = ref.watch(settingsProvider);
    final bgPath =
        inventory.equippedAssetPath ?? cosmetics.selectedTheme.backgroundPath;
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final frame = cosmetics.selectedFrame;
    final drawn = GemFrameStyle.of(frame.id);

    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = SudokuBoardWidget.fitBoard(
          shortestSide: shortest,
          slot: constraints.biggest,
          drawnFrame: drawn != null,
        );
        final boardSize = fit.canvas;
        final gridSize = fit.grid;
        final safeInset = (boardSize - gridSize) / 2;
        final cellSize = gridSize / size;

        return Center(
          child: SizedBox(
            key: SudokuBoardWidget.canvasKey,
            width: boardSize,
            height: boardSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Background (bottom layer)
                if (drawn != null) ...[
                  Positioned.fill(
                    child: IgnorePointer(child: GemFrame(style: drawn)),
                  ),
                  // The chosen board background, which is dark enough for the digits.
                  if (BackgroundCatalog.byId(inventory.equippedBackground ?? '') case final background?)
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(safeInset),
                        child: BoardBackdrop(background: background, still: !settings.boardAnimations),
                      ),
                    ),
                ] else ...[
                  // 1. Background (bottom layer)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(bgPath, fit: BoxFit.cover),
                    ),
                  ),
                  // 2. Image frame (under the grid; taps pass through)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Image.asset(frame.framePath, fit: BoxFit.fill),
                    ),
                  ),
                ],
                // 3. Gameplay grid
                Padding(
                  padding: EdgeInsets.all(safeInset),
                  child: KeyedSubtree(
                    key: SudokuBoardWidget.gridKey,
                    child: _buildGrid(state, cellSize, config, settings, drawn != null),
                  ),
                ),
                // 4. Ornaments (over the grid, taps pass through)
                if (frame.ornaments != null)
                  IgnorePointer(
                    child: _buildOrnaments(frame.ornaments!, safeInset),
                  ),
                // 5. Fireworks (on top of everything, taps pass through)
                for (final burst in _bursts)
                  Positioned.fill(
                    key: ValueKey(burst.id),
                    child: CompletionBurst(
                      cells: [
                        for (final i in burst.cells)
                          Rect.fromLTWH(safeInset + (i % size) * cellSize, safeInset + (i ~/ size) * cellSize,
                              cellSize, cellSize),
                      ],
                      color: burst.color,
                      big: burst.big,
                      onDone: () => setState(() => _bursts.removeWhere((b) => b.id == burst.id)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrnaments(FrameOrnaments ornaments, double safeInset) {
    final children = <Widget>[];
    if (ornaments.top != null) {
      children.add(
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: safeInset,
          child: Image.asset(ornaments.top!, fit: BoxFit.fill),
        ),
      );
    }
    if (ornaments.bottom != null) {
      children.add(
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: safeInset,
          child: Image.asset(ornaments.bottom!, fit: BoxFit.fill),
        ),
      );
    }
    if (ornaments.left != null) {
      children.add(
        Positioned(
          left: 0,
          top: safeInset,
          bottom: safeInset,
          width: safeInset,
          child: Image.asset(ornaments.left!, fit: BoxFit.fill),
        ),
      );
    }
    if (ornaments.right != null) {
      children.add(
        Positioned(
          right: 0,
          top: safeInset,
          bottom: safeInset,
          width: safeInset,
          child: Image.asset(ornaments.right!, fit: BoxFit.fill),
        ),
      );
    }
    return Stack(children: children);
  }

  Widget _buildGrid(
    GameState state,
    double cellSize,
    BoardConfig config,
    SettingsModel settings,
    bool hasDrawnFrame,
  ) {
    final size = config.boardSize;
    final sw = config.subgridWidth;
    final sh = config.subgridHeight;
    final thick = cellSize * 0.09;
    final borderColor = hasDrawnFrame
        ? Colors.transparent
        : (settings.intenseSubgrids
            ? const Color(0xFF777777)
            : const Color(0xFF555555));
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: thick),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: (hasDrawnFrame ? Colors.transparent : borderColor).withValues(alpha: 0.08),
            blurRadius: 6,
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(
          children: List.generate(size, (r) {
            final blockRow = r ~/ sh;
            return Expanded(
              child: Row(
                children: List.generate(size, (c) {
                  final blockCol = c ~/ sw;
                  final blockIdx = blockRow * (size ~/ sw) + blockCol;
                  return Expanded(
                    child: _CellWidget(
                      cell: state.board[r][c],
                      gameState: state,
                      cellSize: cellSize,
                      config: config,
                      settings: settings,
                      blockIndex: blockIdx,
                      isInGlowRow: r == _glowRow,
                      isInGlowCol: c == _glowCol,
                      isInGlowBlock: blockIdx == _glowBlock,
                      glowProgress: _glowController?.drive(
                        CurveTween(curve: Curves.easeOut),
                      ),
                      hasDrawnFrame: hasDrawnFrame,
                      fogged: widget.fog &&
                          FogRule.isHidden(
                            config: config,
                            row: r,
                            col: c,
                            isFixed: state.board[r][c].isFixed,
                            selectedRow: state.selectedRow,
                            selectedCol: state.selectedCol,
                          ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _CellWidget extends ConsumerWidget {
  final SudokuCell cell;
  final GameState gameState;
  final double cellSize;
  final BoardConfig config;
  final SettingsModel settings;
  final int blockIndex;
  final bool isInGlowRow;
  final bool isInGlowCol;
  final bool isInGlowBlock;
  final Animation<double>? glowProgress;
  final bool hasDrawnFrame;

  /// True when fog hides this cell: no digit, no notes and no error colour.
  final bool fogged;

  const _CellWidget({
    required this.cell,
    required this.gameState,
    required this.cellSize,
    required this.config,
    required this.settings,
    required this.blockIndex,
    this.isInGlowRow = false,
    this.isInGlowCol = false,
    this.isInGlowBlock = false,
    this.glowProgress,
    this.hasDrawnFrame = false,
    this.fogged = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isError = cell.isError && !fogged;
    final sw = config.subgridWidth;
    final sh = config.subgridHeight;

    final isSelected =
        gameState.selectedRow == cell.row && gameState.selectedCol == cell.col;
    final hasSelection =
        gameState.selectedRow != null && gameState.selectedCol != null;
    final selectedCell = hasSelection
        ? gameState.board[gameState.selectedRow!][gameState.selectedCol!]
        : null;
    final lockNum = gameState.lockedNumber;
    final showPositionHighlights = lockNum == null && hasSelection;
    final showRegion = showPositionHighlights && settings.highlightRegion;
    final isSameRow = showRegion && gameState.selectedRow == cell.row;
    final isSameCol = showRegion && gameState.selectedCol == cell.col;
    final isSameBlock = showRegion &&
        (gameState.selectedRow! ~/ sh) == (cell.row ~/ sh) &&
        (gameState.selectedCol! ~/ sw) == (cell.col ~/ sw);
    final isSameNumber = lockNum != null
        ? (cell.value != 0 && lockNum == cell.value)
        : (hasSelection &&
              !selectedCell!.isEmpty &&
              selectedCell.value == cell.value);

    // Subgrid alternating background
    final blockRow = cell.row ~/ sh;
    final blockCol = cell.col ~/ sw;
    final subgridShade = (blockRow + blockCol) % 2 == 0
        ? Colors.white.withValues(alpha: 0.02)
        : Colors.white.withValues(alpha: 0.045);

    Color bgColor = subgridShade;
    if (fogged) {
      bgColor = Colors.blueGrey.withValues(alpha: 0.18);
    } else if (isError) {
      bgColor = Colors.red.withValues(alpha: 0.25);
    } else if (isSelected && lockNum == null) {
      bgColor = const Color(0xFF7A5FFF);
    } else if (showPositionHighlights && isSameBlock) {
      bgColor = const Color(0xFF7A5FFF).withValues(alpha: 0.08);
    } else if (settings.highlightSameNumbers && isSameNumber) {
      bgColor = Colors.blueAccent.withValues(
        alpha: settings.similarNumberOpacity,
      );
    } else if (isSameRow || isSameCol) {
      bgColor = Colors.white.withValues(alpha: 0.06);
    }

    final blockSepColor = settings.intenseSubgrids
        ? const Color(0xFF777777)
        : const Color(0xFF555555);
    final thinBorderColor = const Color(0xFF5B4BB7);

    final thick = cellSize * 0.09;
    final thin = cellSize * 0.02;
    final topBorder = (cell.row % sh == 0 && cell.row != 0) ? thick : thin;
    final leftBorder = (cell.col % sw == 0 && cell.col != 0) ? thick : thin;

    final topColor = (hasDrawnFrame && cell.row == 0)
        ? Colors.transparent
        : (topBorder > thin ? blockSepColor : thinBorderColor);
    final leftColor = (hasDrawnFrame && cell.col == 0)
        ? Colors.transparent
        : (leftBorder > thin ? blockSepColor : thinBorderColor);
    final bottomColor = (hasDrawnFrame && cell.row == config.boardSize - 1)
        ? Colors.transparent
        : thinBorderColor;
    final rightColor = (hasDrawnFrame && cell.col == config.boardSize - 1)
        ? Colors.transparent
        : thinBorderColor;

    final glowOpacity = glowProgress?.value ?? 0.0;
    final hasGlow =
        (isInGlowRow || isInGlowCol || isInGlowBlock) &&
        glowOpacity > 0 &&
        cell.value != 0 &&
        !isError;
    Color? glowColor;
    if (hasGlow) {
      final peak = glowOpacity < 0.3
          ? glowOpacity / 0.3
          : (1.0 - glowOpacity) / 0.7;
      glowColor = Color.lerp(
        Colors.transparent,
        const Color(0xFF7A5FFF).withValues(alpha: 0.25),
        peak,
      );
    }

    return GestureDetector(
      onTap: () =>
          ref.read(gameProvider.notifier).selectCell(cell.row, cell.col),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: glowColor ?? bgColor,
          border: Border(
            top: BorderSide(
              color: topColor,
              width: topBorder,
            ),
            left: BorderSide(
              color: leftColor,
              width: leftBorder,
            ),
            bottom: BorderSide(color: bottomColor, width: thin),
            right: BorderSide(color: rightColor, width: thin),
          ),
          boxShadow: isError
              ? [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.2),
                    blurRadius: 4,
                    spreadRadius: 0.5,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Center(child: _buildContent()),
            if (isSelected && lockNum != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF7A5FFF).withValues(alpha: 0.7),
                        width: 2.0,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (fogged) {
      // A faint dot says "something is here" without showing what.
      final filled = cell.value != 0 || cell.notes.isNotEmpty;
      return filled
          ? Icon(Icons.circle, size: cellSize * 0.18, color: Colors.white24)
          : const SizedBox.shrink();
    }
    if (cell.value != 0) {
      return Text(
        cell.value.toString(),
        style: TextStyle(
          fontSize: cellSize * 0.62,
          color: cell.isError
              ? Colors.redAccent
              : cell.isFixed
              ? Colors.white
              : const Color(0xFFBCA6FF),
          fontWeight: cell.isFixed ? FontWeight.bold : FontWeight.w500,
        ),
      );
    }
    if (cell.notes.isNotEmpty) {
      final selectedNumber = gameState.lockedNumber;
      return GridView.count(
        crossAxisCount: config.digits <= 4 ? 2 : 3,
        padding: EdgeInsets.all(cellSize * 0.05),
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(config.digits, (i) {
          final n = i + 1;
          if (cell.notes.contains(n)) {
            return Center(
              child: Text(
                n.toString(),
                style: TextStyle(
                  fontSize: cellSize * 0.16,
                  color: selectedNumber == n
                      ? const Color(0xFFBCA6FF)
                      : cell.noteConflict
                      ? Colors.redAccent
                      : Colors.white70,
                  fontWeight: selectedNumber == n || cell.noteConflict
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      );
    }
    return const SizedBox.shrink();
  }
}
