import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../domain/sudoku_variant.dart';
import '../../../shared/widgets/candy.dart';

class TutorialScreen extends StatefulWidget {
  final int level;
  final SudokuVariant variant;
  final VoidCallback onComplete;

  const TutorialScreen({
    super.key,
    required this.level,
    required this.variant,
    required this.onComplete,
  });

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _currentPage = 0;
  late final PageController _pageCtrl;
  late final List<_TutorialPage> _pages;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    final size = widget.variant.boardSize;
    _pages = [
      _TutorialPage(
        title: 'FILAS',
        subtitle: 'Cada fila tiene los números del 1 al $size sin repetir',
        description: 'En Sudoku, cada FILA debe contener todos los números exactamente una vez.\n\n'
            'Si ves un número repetido en la misma fila, es un error.',
        highlight: _buildRowHighlight(size),
        icon: Icons.view_column_outlined,
        gradientColors: [const Color(0xFF6C63FF), const Color(0xFF3F3D9E)],
      ),
      _TutorialPage(
        title: 'COLUMNAS',
        subtitle: 'Cada columna también tiene los números del 1 al $size sin repetir',
        description: 'Lo mismo aplica para cada COLUMNA.\n\n'
            'No podés repetir el mismo número en una columna.',
        highlight: _buildColumnHighlight(size),
        icon: Icons.view_column_outlined,
        gradientColors: [const Color(0xFFFF6B6B), const Color(0xFFC0392B)],
      ),
      _TutorialPage(
        title: 'BLOQUES',
        subtitle: 'Los bloques de ${widget.variant.config.subgridWidth}x${widget.variant.config.subgridHeight} también',
        description: 'Cada BLOQUE (subgrid) debe tener los números del 1 al $size sin repetir.\n\n'
            'Es la regla más importante del Sudoku.',
        highlight: _buildBlockHighlight(size, widget.variant.config.subgridWidth, widget.variant.config.subgridHeight),
        icon: Icons.grid_view_outlined,
        gradientColors: [const Color(0xFF00B894), const Color(0xFF00695C)],
      ),
    ];
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(duration: 300.ms, curve: Curves.easeInOut);
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      body: CandyBackdrop(
        color: page.gradientColors.first,
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (_, i) => _buildPage(_pages[i], key: ValueKey(i)),
                ),
              ),
              _buildBottomNav(isLast),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: List.generate(_pages.length, (i) {
          final isActive = i <= _currentPage;
          return Expanded(
            child: AnimatedContainer(
              duration: 300.ms,
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPage(_TutorialPage page, {Key? key}) {
    Text body(String text, double size) => Text(text,
        textAlign: TextAlign.center, style: TextStyle(fontSize: size, height: 1.4, color: Colors.white));
    return Center(
      key: key,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(page.icon, size: 40, color: CandyColors.gold),
                  const SizedBox(width: 10),
                  Flexible(child: FittedBox(child: CandyBanner(page.title, fontSize: 28))),
                ],
              ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 12),
              body(page.subtitle, 17),
              const SizedBox(height: 16),
              CandyPanel(
                accent: page.gradientColors.first,
                padding: const EdgeInsets.all(8),
                child: _buildMiniBoard(page.highlight),
              ),
              const SizedBox(height: 16),
              body(page.description, 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniBoard(Set<String> highlighted) {
    final size = widget.variant.boardSize;
    // As big as the screen allows both ways: wide tablets are not tall.
    final screen = MediaQuery.of(context).size;
    final side = [screen.width - 100, screen.height * 0.42, 420.0].reduce((a, b) => a < b ? a : b);
    final cellSize = side / size;
    final sw = widget.variant.config.subgridWidth;
    final sh = widget.variant.config.subgridHeight;

    return Container(
      key: const ValueKey('tutorial_board'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(size, (r) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(size, (c) {
              final key = '$r,$c';
              final isHighlighted = highlighted.contains(key);
              return Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? Colors.amber.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.05),
                  border: _buildBorder(r, c, size, sw, sh),
                ),
                child: Center(
                  child: Text('${r * size + c + 1}',
                      style: TextStyle(fontSize: cellSize * 0.3,
                          color: isHighlighted ? Colors.white : Colors.white38)),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Border _buildBorder(int r, int c, int size, int sw, int sh) {
    final thick = 1.5;
    final thin = 0.5;
    return Border(
      top: BorderSide(color: Colors.white24, width: r % sh == 0 && r != 0 ? thick : thin),
      left: BorderSide(color: Colors.white24, width: c % sw == 0 && c != 0 ? thick : thin),
      bottom: BorderSide(color: Colors.white24, width: thin),
      right: BorderSide(color: Colors.white24, width: thin),
    );
  }

  Widget _buildBottomNav(bool isLast) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: 320,
        child: CandyButton(
          label: isLast ? '¡A JUGAR!' : 'SIGUIENTE',
          color: isLast ? CandyColors.green : CandyColors.pink,
          height: 58,
          fontSize: 20,
          expand: true,
          onPressed: _goNext,
        ),
      ),
    );
  }
}

class _TutorialPage {
  final String title;
  final String subtitle;
  final String description;
  final Set<String> highlight;
  final IconData icon;
  final List<Color> gradientColors;

  const _TutorialPage({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.highlight,
    required this.icon,
    required this.gradientColors,
  });
}

Set<String> _buildRowHighlight(int size) {
  final cells = <String>{};
  for (var c = 0; c < size; c++) { cells.add('0,$c'); }
  return cells;
}

Set<String> _buildColumnHighlight(int size) {
  final cells = <String>{};
  for (var r = 0; r < size; r++) { cells.add('$r,0'); }
  return cells;
}

Set<String> _buildBlockHighlight(int size, int sw, int sh) {
  final cells = <String>{};
  for (var r = 0; r < sh; r++) {
    for (var c = 0; c < sw; c++) {
      cells.add('$r,$c');
    }
  }
  return cells;
}
