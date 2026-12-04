import '../domain/lesson.dart';
import '../domain/technique_finder.dart';
import 'lesson_positions.dart';

/// Turns real puzzle positions into the demonstration and practice of a lesson.
class LessonBuilder {
  static List<LessonStep> demonstration(TechniqueKind kind) {
    final p = _Position(kind, lessonPositions[kind]!.first);
    final m = p.match;
    LessonStep step(String title, String text,
            {List<CellHighlight> highlights = const [],
            bool showRemoved = false,
            bool linked = false}) =>
        LessonStep(
          title: title,
          description: text,
          boardValues: p.values,
          candidates: p.candidates,
          highlights: highlights,
          eliminations: showRemoved ? p.removed : const [],
          arrows: linked ? p.arrows : const [],
        );

    return [
      step('Mira la zona', p.where, highlights: p.zone),
      step('Reconoce el patrón', p.why, highlights: p.pattern, linked: true),
      step(m.placement != null ? 'Coloca el número' : 'Elimina candidatos', p.result,
          highlights: p.pattern, showRemoved: true),
    ];
  }

  static List<LessonExercise> exercises(TechniqueKind kind) => [
        for (final position in lessonPositions[kind]!) ..._Position(kind, position).exercises,
      ];
}

class _Position {
  final TechniqueKind kind;
  final List<int> values;
  final Map<int, Set<int>> candidates;
  final TechniqueMatch match;
  final List<TechniqueMatch> all;

  factory _Position(TechniqueKind kind, LessonPosition position) {
    final grid = CandidateGrid(position.values, position.candidates);
    final all = TechniqueFinder.find(grid, kind);
    return _Position._(
      kind,
      grid.values,
      {
        for (var i = 0; i < 81; i++)
          if (grid.candidates[i].isNotEmpty) i: grid.candidates[i],
      },
      all.firstWhere((m) => m.key == position.matchKey),
      all,
    );
  }

  _Position._(this.kind, this.values, this.candidates, this.match, this.all);

  String get digit => '${match.digits.first}';

  String get digits {
    final text = [for (final d in match.digits) '$d'];
    return text.length == 1
        ? text.single
        : '${text.sublist(0, text.length - 1).join(', ')} y ${text.last}';
  }

  String get unit => CandidateGrid.unitName(match.unit!);
  String get target => CandidateGrid.unitName(match.target!);
  String get cells => match.cells.map((i) => '(${CandidateGrid.cellName(i)})').join(', ');

  List<CellHighlight> _mark(Iterable<int> list, String color) =>
      [for (final i in list) CellHighlight(cellIndex: i, color: color)];

  List<CellHighlight> get pattern => _mark(match.cells, 'warning');

  List<CellHighlight> get zone => match.unit == null
      ? pattern
      : _mark(CandidateGrid.units[match.unit!], 'info');

  List<CellElimination> get removed => [
        for (final MapEntry(key: cell, value: list) in match.eliminations.entries)
          for (final d in list) CellElimination(cellIndex: cell, candidate: d),
      ];

  bool get _isFish =>
      kind == TechniqueKind.xWing ||
      kind == TechniqueKind.swordfish ||
      kind == TechniqueKind.jellyfish;

  bool get _isWing => kind == TechniqueKind.xyWing || kind == TechniqueKind.xyzWing;

  /// Chains and single digit patterns: practised by finding what they remove.
  bool get _isChain => kind.index >= TechniqueKind.skyscraper.index;

  bool get _isPlacement => match.placement != null;

  /// Candidate that is tried until the board breaks.
  bool get _isTrial =>
      kind == TechniqueKind.nishio || kind == TechniqueKind.bowmanBingo;

  bool get _isPath =>
      kind == TechniqueKind.wWing ||
      kind == TechniqueKind.remotePairs ||
      kind == TechniqueKind.xyChain ||
      kind == TechniqueKind.xCycle ||
      kind == TechniqueKind.skyscraper ||
      kind == TechniqueKind.stringKite ||
      kind == TechniqueKind.turbotFish ||
      kind == TechniqueKind.aicBasics ||
      kind == TechniqueKind.aicFull ||
      kind == TechniqueKind.niceLoopBasics ||
      kind == TechniqueKind.niceLoopFull;

  List<BoardArrow> get arrows => [
        if (_isPath)
          for (var i = 0; i + 1 < match.cells.length; i++)
            BoardArrow(fromIndex: match.cells[i], toIndex: match.cells[i + 1]),
      ];

  String get _ends => '${CandidateGrid.cellName(match.cells.first)} y '
      '${CandidateGrid.cellName(match.cells.last)}';

  String get _name => switch (kind) {
        TechniqueKind.nakedPair => 'la pareja visible',
        TechniqueKind.hiddenPair => 'la pareja oculta',
        TechniqueKind.nakedTriple => 'el trío visible',
        TechniqueKind.hiddenTriple => 'el trío oculto',
        TechniqueKind.nakedQuad => 'el cuarteto visible',
        TechniqueKind.hiddenQuad => 'el cuarteto oculto',
        TechniqueKind.xWing => 'el X-Wing',
        TechniqueKind.swordfish => 'el Swordfish',
        TechniqueKind.jellyfish => 'el Jellyfish',
        TechniqueKind.xyWing => 'el Ala-XY',
        TechniqueKind.xyzWing => 'el Ala-XYZ',
        TechniqueKind.skyscraper => 'el Rascacielos',
        TechniqueKind.stringKite => 'la Cometa',
        TechniqueKind.turbotFish => 'el Pez Turbot',
        TechniqueKind.emptyRectangle => 'el Rectángulo Vacío',
        TechniqueKind.wWing => 'el Ala-W',
        TechniqueKind.remotePairs => 'los Pares Remotos',
        TechniqueKind.coloringTrap || TechniqueKind.coloringWrap => 'el coloreo',
        TechniqueKind.xyChain => 'la cadena XY',
        TechniqueKind.xCycle => 'la cadena X',
        TechniqueKind.alsBasics || TechniqueKind.alsXz => 'el ALS-XZ',
        TechniqueKind.aicBasics || TechniqueKind.aicFull => 'la cadena AIC',
        TechniqueKind.niceLoopBasics || TechniqueKind.niceLoopFull => 'el Nice Loop',
        TechniqueKind.uniqueRectangle => 'el Rectángulo Único',
        TechniqueKind.finnedXWing => 'el X-Wing con aleta',
        TechniqueKind.wxyzWing => 'el Ala-WXYZ',
        TechniqueKind.multipleColors => 'el coloreo múltiple',
        TechniqueKind.groupedChain || TechniqueKind.groupedAic => 'la cadena agrupada',
        TechniqueKind.deathBlossom => 'la Flor Mortal',
        TechniqueKind.krakenFish => 'el Pez Kraken',
        TechniqueKind.sueDeCoq => 'el Sue de Coq',
        TechniqueKind.mug => 'el MUG',
        _ => 'el patrón',
      };

  String get where => switch (kind) {
        TechniqueKind.gurth => 'Compara cada número dado con el de la posición opuesta.',
        TechniqueKind.mug => 'Casi todas las celdas tienen dos candidatos: mira las que tienen tres.',
        TechniqueKind.deathBlossom => 'Busca una celda de tres candidatos que vea tres grupos casi cerrados.',
        TechniqueKind.sueDeCoq => 'Mira dos celdas que compartan caja y línea y sumen cuatro candidatos.',
        _ when _isTrial => 'Supón un candidato y sigue lo que obliga hasta que algo no cierre.',
        TechniqueKind.trialAndError => 'Elige una celda de dos candidatos y prueba uno.',
        TechniqueKind.forcingChain ||
        TechniqueKind.dynamicForcing =>
          'Sigue por separado cada candidato de la celda destacada.',
        TechniqueKind.template ||
        TechniqueKind.patternOverlay =>
          'Imagina todas las formas de colocar los nueve $digit.',
        TechniqueKind.bugPlusOne => 'Busca la única celda con tres candidatos.',
        TechniqueKind.alsBasics ||
        TechniqueKind.alsXz =>
          'Busca grupos de N celdas con N+1 candidatos.',
        TechniqueKind.aicBasics ||
        TechniqueKind.aicFull ||
        TechniqueKind.niceLoopBasics ||
        TechniqueKind.niceLoopFull =>
          'Alterna enlaces fuertes (si no es uno, es el otro) y débiles (no pueden ser ambos).',
        TechniqueKind.uniqueRectangle => 'Busca rectángulos de dos filas, dos columnas y dos cajas.',
        TechniqueKind.nakedSingle => 'Revisa los candidatos anotados celda por celda.',
        _ when _isFish => 'Sigue solo el candidato $digit por filas y columnas.',
        _ when _isWing => 'Busca celdas con pocos candidatos que se vean entre sí.',
        TechniqueKind.remotePairs ||
        TechniqueKind.xyChain ||
        TechniqueKind.wWing =>
          'Busca celdas con solo dos candidatos y síguelas una a una.',
        TechniqueKind.krakenFish =>
          'Sigue el candidato $digit: una fila lo tiene en solo dos lugares y en otra '
              'casi encaja, pero le sobra una aleta.',
        _ when _isChain =>
          'Sigue el candidato $digit: fíjate dónde le quedan solo dos lugares.',
        _ => 'Concéntrate en $unit.',
      };

  String get why => switch (kind) {
        TechniqueKind.multipleColors =>
          'Hay dos grupos de colores del $digit que chocan entre sí: al menos uno de los '
              'colores opuestos es verdadero.',
        TechniqueKind.groupedChain ||
        TechniqueKind.groupedAic =>
          'Algunos eslabones son grupos de celdas. La cadena garantiza que una de sus '
              'puntas es un $digit.',
        TechniqueKind.deathBlossom =>
          'Valga lo que valga la celda central, uno de los tres grupos queda obligado a '
              'usar el $digit.',
        TechniqueKind.krakenFish =>
          'O vale el X-Wing, o vale una aleta; en los dos caminos esa celda pierde el $digit.',
        TechniqueKind.sueDeCoq =>
          'Cada socia se queda con dos de los cuatro números, así que ninguno puede usarse '
              'en otra parte de su zona.',
        TechniqueKind.mug =>
          'Si todos los candidatos extra fueran falsos habría dos soluciones: al menos uno '
              'es verdadero.',
        TechniqueKind.gurth =>
          'Los números dados se corresponden al girar medio turno, y solo el $digit se '
              'corresponde consigo mismo: va en el centro.',
        TechniqueKind.nishio =>
          'Si pones $digit ahí y sigues solo los $digit, alguna zona se queda sin lugar para él.',
        TechniqueKind.bowmanBingo =>
          'Si pones $digit ahí y completas lo obligado, el tablero llega a un imposible.',
        TechniqueKind.trialAndError =>
          'El otro candidato de $cells lleva a un imposible, así que queda este.',
        TechniqueKind.forcingChain =>
          'Pongas lo que pongas en la celda de partida, se llega al mismo resultado.',
        TechniqueKind.dynamicForcing =>
          'Todos los candidatos de la celda de partida, usando también candidatos bloqueados, '
              'terminan en la misma eliminación.',
        TechniqueKind.template =>
          'Ninguna forma válida de colocar los nueve $digit usa las celdas tachadas.',
        TechniqueKind.patternOverlay =>
          'Todas las formas válidas de colocar los nueve $digit pasan por $cells.',
        TechniqueKind.bugPlusOne =>
          'Sin el $digit en $cells todo quedaría en parejas y habría dos soluciones.',
        TechniqueKind.alsBasics ||
        TechniqueKind.alsXz =>
          'Dos grupos casi cerrados comparten un número que solo puede ir en uno de ellos; '
              'entonces el otro grupo queda cerrado y contiene el $digit.',
        TechniqueKind.aicBasics ||
        TechniqueKind.aicFull =>
          'La cadena garantiza que al menos una de sus dos puntas es verdadera.',
        TechniqueKind.niceLoopBasics ||
        TechniqueKind.niceLoopFull =>
          'La cadena se cierra sobre sí misma: cada enlace débil pasa a ser obligatorio.',
        TechniqueKind.uniqueRectangle =>
          'Tres esquinas solo admiten $digits. Si la cuarta también, habría dos soluciones.',
        TechniqueKind.finnedXWing =>
          'Es un X-Wing con una aleta: o vale el X-Wing o vale la aleta; solo se tacha lo '
              'que ambos casos descartan.',
        TechniqueKind.wxyzWing =>
          'Una de las celdas que tienen $digit en este grupo de cuatro debe serlo.',
        TechniqueKind.fullHouse => 'En $unit queda una sola celda vacía.',
        TechniqueKind.nakedSingle =>
          'La celda $cells admite un único candidato: los otros ocho números '
              'ya están en su fila, columna o caja.',
        TechniqueKind.hiddenSingle =>
          'En $unit el $digit solo cabe en $cells, aunque esa celda tenga más candidatos.',
        TechniqueKind.pointing || TechniqueKind.claiming =>
          'En $unit todos los $digit posibles caen dentro de $target.',
        TechniqueKind.nakedPair ||
        TechniqueKind.nakedTriple ||
        TechniqueKind.nakedQuad =>
          'Las celdas $cells solo admiten $digits: esos números se reparten entre ellas.',
        TechniqueKind.hiddenPair ||
        TechniqueKind.hiddenTriple ||
        TechniqueKind.hiddenQuad =>
          'En $unit los números $digits solo caben en $cells.',
        _ when _isFish =>
          'El $digit queda encerrado en ${match.cells.length} celdas: sus filas y columnas '
              'se cubren unas a otras, así que cada una recibe un $digit dentro del patrón.',
        TechniqueKind.xyWing =>
          'El pivote ${CandidateGrid.cellName(match.cells.first)} ve dos alas. Sea cual sea '
              'su valor, una de las alas termina siendo $digit.',
        TechniqueKind.skyscraper ||
        TechniqueKind.stringKite ||
        TechniqueKind.turbotFish =>
          'Hay dos parejas donde el $digit solo tiene dos lugares, unidas entre sí: '
              'al menos una de las puntas ($_ends) es un $digit.',
        TechniqueKind.emptyRectangle =>
          'En una caja el $digit forma una cruz y fuera de ella hay una línea con solo dos '
              'lugares. Pongas donde pongas el $digit, la celda objetivo queda descartada.',
        TechniqueKind.wWing =>
          'Dos celdas gemelas ($_ends) están unidas por una línea con solo dos lugares: '
              'al menos una de las gemelas vale $digit.',
        TechniqueKind.remotePairs =>
          'La cadena alterna $digits. Las puntas ($_ends) siempre toman valores distintos.',
        TechniqueKind.coloringTrap =>
          'Pinta el $digit alternando dos colores: uno de los dos es el verdadero. '
              'Una celda que ve ambos colores no puede ser $digit.',
        TechniqueKind.coloringWrap =>
          'Pinta el $digit alternando dos colores. Un color se repite en la misma unidad, '
              'así que ese color entero es falso.',
        TechniqueKind.xyChain =>
          'Si una punta no es $digit, la cadena obliga a que la otra lo sea ($_ends).',
        TechniqueKind.xCycle =>
          'Los lugares únicos del $digit se alternan: al menos una punta ($_ends) es $digit.',
        _ =>
          'El pivote ${CandidateGrid.cellName(match.cells.first)} y sus dos alas comparten '
              'el $digit: una de las tres celdas tiene que serlo.',
      };

  String get result {
    if (match.placement != null) return 'Va un $digit en $cells.';
    final spots = match.eliminations.entries
        .map((e) => '${(e.value.toList()..sort()).join(', ')} en ${CandidateGrid.cellName(e.key)}')
        .join('; ');
    return 'Se tacha: $spots.';
  }

  LessonExercise _exercise(PracticeType type, String question, List<int> answer,
          {List<CellHighlight> highlights = const []}) =>
      LessonExercise(
        type: type,
        question: question,
        boardValues: values,
        candidates: candidates,
        highlights: highlights,
        correctAnswer: answer,
        feedbackCorrect: '$why $result',
        feedbackIncorrect: where,
      );

  List<LessonExercise> get exercises {
    const cell = PracticeType.tapCell;
    const many = PracticeType.tapCells;
    const number = PracticeType.tapCandidate;
    final size = match.cells.length;

    final placements = [
      for (final m in all)
        if (m.placement != null && m.digits.first == match.digits.first) m.placement!,
    ];
    final removable = {
      for (final m in all)
        if (m.digits.first == match.digits.first) ...m.eliminations.keys,
    }.toList();

    return switch (kind) {
      TechniqueKind.gurth => [
          _exercise(cell, 'El puzzle es simétrico. Toca la celda que la simetría decide.',
              match.cells),
          _exercise(number, '¿Qué número va en el centro destacado?', match.digits,
              highlights: pattern),
        ],
      _ when _isPlacement && _isChain => [
          _exercise(cell, 'Toca una celda donde ahora quede decidido un $digit.', placements,
              highlights: pattern),
          _exercise(number, '¿Qué número queda decidido en la celda destacada?', match.digits,
              highlights: _mark([match.placement!], 'primary')),
        ],
      _ when _isTrial => [
          _exercise(cell, 'Toca una celda donde probar un $digit lleve a una contradicción.',
              removable),
          _exercise(number, '¿Qué candidato de la celda destacada es imposible?', match.digits,
              highlights: pattern),
        ],
      _ when _isChain => [
          _exercise(
              cell,
              'Las celdas destacadas forman $_name. Toca una celda donde ahora se pueda '
                  'tachar $digits.',
              [...match.eliminations.keys],
              highlights: pattern),
          _exercise(
              number,
              match.digits.length > 1
                  ? '¿Qué dos números permite tachar $_name destacado? Tócalos.'
                  : '¿Qué número permite tachar $_name? Está en las celdas destacadas.',
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.nakedSingle => [
          _exercise(cell, 'Toca una celda que tenga un solo candidato.',
              [for (final m in all) m.placement!]),
          _exercise(number, '¿Qué número va en la celda destacada? Tócalo.', match.digits,
              highlights: pattern),
        ],
      TechniqueKind.fullHouse => [
          _exercise(cell, 'Toca la única celda vacía de $unit.', match.cells),
          _exercise(number, '¿Qué número completa $unit? Tócalo.', match.digits,
              highlights: pattern),
        ],
      TechniqueKind.hiddenSingle => [
          _exercise(cell, '¿En qué celda de $unit va el $digit? Tócala.', match.cells,
              highlights: zone),
          _exercise(
              number,
              'Un número de $unit solo cabe en la celda destacada. ¿Cuál es?',
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.pointing || TechniqueKind.claiming => [
          _exercise(many, 'Toca todas las celdas de $unit donde puede ir el $digit.', match.cells,
              highlights: zone),
          _exercise(
              number,
              'Las celdas destacadas encierran un número y permiten tacharlo en el resto '
                  'de $target. ¿Cuál?',
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.nakedPair ||
      TechniqueKind.nakedTriple ||
      TechniqueKind.nakedQuad => [
          _exercise(many, 'Toca las $size celdas de $unit que forman $_name.', match.cells,
              highlights: zone),
          _exercise(
              number,
              '¿Qué números se tachan del resto de $unit gracias a las celdas destacadas?',
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.hiddenPair ||
      TechniqueKind.hiddenTriple ||
      TechniqueKind.hiddenQuad => [
          _exercise(many, 'Toca las $size celdas de $unit que forman $_name.', match.cells,
              highlights: zone),
          _exercise(number, '¿Qué $size números quedan reservados en las celdas destacadas?',
              match.digits,
              highlights: pattern),
        ],
      _ => [
          _exercise(many, 'Toca las $size celdas que forman $_name del $digit.', match.cells),
          _exercise(number, '¿Qué número permiten tachar las celdas destacadas?', match.digits,
              highlights: pattern),
        ],
    };
  }
}
