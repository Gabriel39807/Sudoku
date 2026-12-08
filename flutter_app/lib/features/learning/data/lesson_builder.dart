import '../../../l10n/catalog/catalog.dart';
import '../../../l10n/l10n.dart';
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
      step(tr('Mira la zona'), p.where, highlights: p.zone),
      step(tr('Reconoce el patrón'), p.why, highlights: p.pattern, linked: true),
      step(m.placement != null ? tr('Coloca el número') : tr('Elimina candidatos'), p.result,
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
        : '${text.sublist(0, text.length - 1).join(', ')}${currentL10n.commonAnd}${text.last}';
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

  String get _ends => '${CandidateGrid.cellName(match.cells.first)}${currentL10n.commonAnd}'
      '${CandidateGrid.cellName(match.cells.last)}';

  String get _pivot => CandidateGrid.cellName(match.cells.first);

  int get _count => match.cells.length;

  String get _name => switch (kind) {
        TechniqueKind.nakedPair => tr('la pareja visible'),
        TechniqueKind.hiddenPair => tr('la pareja oculta'),
        TechniqueKind.nakedTriple => tr('el trío visible'),
        TechniqueKind.hiddenTriple => tr('el trío oculto'),
        TechniqueKind.nakedQuad => tr('el cuarteto visible'),
        TechniqueKind.hiddenQuad => tr('el cuarteto oculto'),
        TechniqueKind.xWing => tr('el X-Wing'),
        TechniqueKind.swordfish => tr('el Swordfish'),
        TechniqueKind.jellyfish => tr('el Jellyfish'),
        TechniqueKind.xyWing => tr('el Ala-XY'),
        TechniqueKind.xyzWing => tr('el Ala-XYZ'),
        TechniqueKind.skyscraper => tr('el Rascacielos'),
        TechniqueKind.stringKite => tr('la Cometa'),
        TechniqueKind.turbotFish => tr('el Pez Turbot'),
        TechniqueKind.emptyRectangle => tr('el Rectángulo Vacío'),
        TechniqueKind.wWing => tr('el Ala-W'),
        TechniqueKind.remotePairs => tr('los Pares Remotos'),
        TechniqueKind.coloringTrap || TechniqueKind.coloringWrap => tr('el coloreo'),
        TechniqueKind.xyChain => tr('la cadena XY'),
        TechniqueKind.xCycle => tr('la cadena X'),
        TechniqueKind.alsBasics || TechniqueKind.alsXz => tr('el ALS-XZ'),
        TechniqueKind.aicBasics || TechniqueKind.aicFull => tr('la cadena AIC'),
        TechniqueKind.niceLoopBasics || TechniqueKind.niceLoopFull => tr('el Nice Loop'),
        TechniqueKind.uniqueRectangle => tr('el Rectángulo Único'),
        TechniqueKind.finnedXWing => tr('el X-Wing con aleta'),
        TechniqueKind.wxyzWing => tr('el Ala-WXYZ'),
        TechniqueKind.multipleColors => tr('el coloreo múltiple'),
        TechniqueKind.groupedChain || TechniqueKind.groupedAic => tr('la cadena agrupada'),
        TechniqueKind.deathBlossom => tr('la Flor Mortal'),
        TechniqueKind.krakenFish => tr('el Pez Kraken'),
        TechniqueKind.sueDeCoq => tr('el Sue de Coq'),
        TechniqueKind.mug => tr('el MUG'),
        _ => tr('el patrón'),
      };

  String get where => switch (kind) {
        TechniqueKind.gurth => tr('Compara cada número dado con el de la posición opuesta.'),
        TechniqueKind.mug => tr('Casi todas las celdas tienen dos candidatos: mira las que tienen tres.'),
        TechniqueKind.deathBlossom => tr('Busca una celda de tres candidatos que vea tres grupos casi cerrados.'),
        TechniqueKind.sueDeCoq => tr('Mira dos celdas que compartan caja y línea y sumen cuatro candidatos.'),
        _ when _isTrial => tr('Supón un candidato y sigue lo que obliga hasta que algo no cierre.'),
        TechniqueKind.trialAndError => tr('Elige una celda de dos candidatos y prueba uno.'),
        TechniqueKind.forcingChain ||
        TechniqueKind.dynamicForcing =>
          tr('Sigue por separado cada candidato de la celda destacada.'),
        TechniqueKind.template ||
        TechniqueKind.patternOverlay =>
          trf('Imagina todas las formas de colocar los nueve {digit}.', {'digit': digit}),
        TechniqueKind.bugPlusOne => tr('Busca la única celda con tres candidatos.'),
        TechniqueKind.alsBasics ||
        TechniqueKind.alsXz =>
          tr('Busca grupos de N celdas con N+1 candidatos.'),
        TechniqueKind.aicBasics ||
        TechniqueKind.aicFull ||
        TechniqueKind.niceLoopBasics ||
        TechniqueKind.niceLoopFull =>
          tr('Alterna enlaces fuertes (si no es uno, es el otro) y débiles (no pueden ser ambos).'),
        TechniqueKind.uniqueRectangle => tr('Busca rectángulos de dos filas, dos columnas y dos cajas.'),
        TechniqueKind.nakedSingle => tr('Revisa los candidatos anotados celda por celda.'),
        _ when _isFish => trf('Sigue solo el candidato {digit} por filas y columnas.', {'digit': digit}),
        _ when _isWing => tr('Busca celdas con pocos candidatos que se vean entre sí.'),
        TechniqueKind.remotePairs ||
        TechniqueKind.xyChain ||
        TechniqueKind.wWing =>
          tr('Busca celdas con solo dos candidatos y síguelas una a una.'),
        TechniqueKind.krakenFish =>
          trf('Sigue el candidato {digit}: una fila lo tiene en solo dos lugares y en otra casi encaja, pero le sobra una aleta.', {'digit': digit}),
        _ when _isChain =>
          trf('Sigue el candidato {digit}: fíjate dónde le quedan solo dos lugares.', {'digit': digit}),
        _ => trf('Concéntrate en {unit}.', {'unit': unit}),
      };

  String get why => switch (kind) {
        TechniqueKind.multipleColors =>
          trf('Hay dos grupos de colores del {digit} que chocan entre sí: al menos uno de los colores opuestos es verdadero.', {'digit': digit}),
        TechniqueKind.groupedChain ||
        TechniqueKind.groupedAic =>
          trf('Algunos eslabones son grupos de celdas. La cadena garantiza que una de sus puntas es un {digit}.', {'digit': digit}),
        TechniqueKind.deathBlossom =>
          trf('Valga lo que valga la celda central, uno de los tres grupos queda obligado a usar el {digit}.', {'digit': digit}),
        TechniqueKind.krakenFish =>
          trf('O vale el X-Wing, o vale una aleta; en los dos caminos esa celda pierde el {digit}.', {'digit': digit}),
        TechniqueKind.sueDeCoq =>
          tr('Cada socia se queda con dos de los cuatro números, así que ninguno puede usarse en otra parte de su zona.'),
        TechniqueKind.mug =>
          tr('Si todos los candidatos extra fueran falsos habría dos soluciones: al menos uno es verdadero.'),
        TechniqueKind.gurth =>
          trf('Los números dados se corresponden al girar medio turno, y solo el {digit} se corresponde consigo mismo: va en el centro.', {'digit': digit}),
        TechniqueKind.nishio =>
          trf('Si pones {digit} ahí y sigues solo los {digit}, alguna zona se queda sin lugar para él.', {'digit': digit}),
        TechniqueKind.bowmanBingo =>
          trf('Si pones {digit} ahí y completas lo obligado, el tablero llega a un imposible.', {'digit': digit}),
        TechniqueKind.trialAndError =>
          trf('El otro candidato de {cells} lleva a un imposible, así que queda este.', {'cells': cells}),
        TechniqueKind.forcingChain =>
          tr('Pongas lo que pongas en la celda de partida, se llega al mismo resultado.'),
        TechniqueKind.dynamicForcing =>
          tr('Todos los candidatos de la celda de partida, usando también candidatos bloqueados, terminan en la misma eliminación.'),
        TechniqueKind.template =>
          trf('Ninguna forma válida de colocar los nueve {digit} usa las celdas tachadas.', {'digit': digit}),
        TechniqueKind.patternOverlay =>
          trf('Todas las formas válidas de colocar los nueve {digit} pasan por {cells}.', {'digit': digit, 'cells': cells}),
        TechniqueKind.bugPlusOne =>
          trf('Sin el {digit} en {cells} todo quedaría en parejas y habría dos soluciones.', {'digit': digit, 'cells': cells}),
        TechniqueKind.alsBasics ||
        TechniqueKind.alsXz =>
          trf('Dos grupos casi cerrados comparten un número que solo puede ir en uno de ellos; entonces el otro grupo queda cerrado y contiene el {digit}.', {'digit': digit}),
        TechniqueKind.aicBasics ||
        TechniqueKind.aicFull =>
          tr('La cadena garantiza que al menos una de sus dos puntas es verdadera.'),
        TechniqueKind.niceLoopBasics ||
        TechniqueKind.niceLoopFull =>
          tr('La cadena se cierra sobre sí misma: cada enlace débil pasa a ser obligatorio.'),
        TechniqueKind.uniqueRectangle =>
          trf('Tres esquinas solo admiten {digits}. Si la cuarta también, habría dos soluciones.', {'digits': digits}),
        TechniqueKind.finnedXWing =>
          tr('Es un X-Wing con una aleta: o vale el X-Wing o vale la aleta; solo se tacha lo que ambos casos descartan.'),
        TechniqueKind.wxyzWing =>
          trf('Una de las celdas que tienen {digit} en este grupo de cuatro debe serlo.', {'digit': digit}),
        TechniqueKind.fullHouse => trf('En {unit} queda una sola celda vacía.', {'unit': unit}),
        TechniqueKind.nakedSingle =>
          trf('La celda {cells} admite un único candidato: los otros ocho números ya están en su fila, columna o caja.', {'cells': cells}),
        TechniqueKind.hiddenSingle =>
          trf('En {unit} el {digit} solo cabe en {cells}, aunque esa celda tenga más candidatos.', {'digit': digit, 'cells': cells, 'unit': unit}),
        TechniqueKind.pointing || TechniqueKind.claiming =>
          trf('En {unit} todos los {digit} posibles caen dentro de {target}.', {'target': target, 'digit': digit, 'unit': unit}),
        TechniqueKind.nakedPair ||
        TechniqueKind.nakedTriple ||
        TechniqueKind.nakedQuad =>
          trf('Las celdas {cells} solo admiten {digits}: esos números se reparten entre ellas.', {'digits': digits, 'cells': cells}),
        TechniqueKind.hiddenPair ||
        TechniqueKind.hiddenTriple ||
        TechniqueKind.hiddenQuad =>
          trf('En {unit} los números {digits} solo caben en {cells}.', {'digits': digits, 'cells': cells, 'unit': unit}),
        _ when _isFish =>
          trf('El {digit} queda encerrado en {count} celdas: sus filas y columnas se cubren unas a otras, así que cada una recibe un {digit} dentro del patrón.', {'count': _count, 'digit': digit}),
        TechniqueKind.xyWing =>
          trf('El pivote {pivot} ve dos alas. Sea cual sea su valor, una de las alas termina siendo {digit}.', {'pivot': _pivot, 'digit': digit}),
        TechniqueKind.skyscraper ||
        TechniqueKind.stringKite ||
        TechniqueKind.turbotFish =>
          trf('Hay dos parejas donde el {digit} solo tiene dos lugares, unidas entre sí: al menos una de las puntas ({ends}) es un {digit}.', {'ends': _ends, 'digit': digit}),
        TechniqueKind.emptyRectangle =>
          trf('En una caja el {digit} forma una cruz y fuera de ella hay una línea con solo dos lugares. Pongas donde pongas el {digit}, la celda objetivo queda descartada.', {'digit': digit}),
        TechniqueKind.wWing =>
          trf('Dos celdas gemelas ({ends}) están unidas por una línea con solo dos lugares: al menos una de las gemelas vale {digit}.', {'ends': _ends, 'digit': digit}),
        TechniqueKind.remotePairs =>
          trf('La cadena alterna {digits}. Las puntas ({ends}) siempre toman valores distintos.', {'digits': digits, 'ends': _ends}),
        TechniqueKind.coloringTrap =>
          trf('Pinta el {digit} alternando dos colores: uno de los dos es el verdadero. Una celda que ve ambos colores no puede ser {digit}.', {'digit': digit}),
        TechniqueKind.coloringWrap =>
          trf('Pinta el {digit} alternando dos colores. Un color se repite en la misma unidad, así que ese color entero es falso.', {'digit': digit}),
        TechniqueKind.xyChain =>
          trf('Si una punta no es {digit}, la cadena obliga a que la otra lo sea ({ends}).', {'ends': _ends, 'digit': digit}),
        TechniqueKind.xCycle =>
          trf('Los lugares únicos del {digit} se alternan: al menos una punta ({ends}) es {digit}.', {'ends': _ends, 'digit': digit}),
        _ =>
          trf('El pivote {pivot} y sus dos alas comparten el {digit}: una de las tres celdas tiene que serlo.', {'pivot': _pivot, 'digit': digit}),
      };

  String get result {
    if (match.placement != null) return trf('Va un {digit} en {cells}.', {'digit': digit, 'cells': cells});
    final spots = match.eliminations.entries
        .map((e) => trf(tr('{nums} en {cell}'), {'nums': (e.value.toList()..sort()).join(', '), 'cell': CandidateGrid.cellName(e.key)}))
        .join('; ');
    return trf('Se tacha: {spots}.', {'spots': spots});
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
          _exercise(cell, tr('El puzzle es simétrico. Toca la celda que la simetría decide.'),
              match.cells),
          _exercise(number, tr('¿Qué número va en el centro destacado?'), match.digits,
              highlights: pattern),
        ],
      _ when _isPlacement && _isChain => [
          _exercise(cell, trf('Toca una celda donde ahora quede decidido un {digit}.', {'digit': digit}), placements,
              highlights: pattern),
          _exercise(number, tr('¿Qué número queda decidido en la celda destacada?'), match.digits,
              highlights: _mark([match.placement!], 'primary')),
        ],
      _ when _isTrial => [
          _exercise(cell, trf('Toca una celda donde probar un {digit} lleve a una contradicción.', {'digit': digit}),
              removable),
          _exercise(number, tr('¿Qué candidato de la celda destacada es imposible?'), match.digits,
              highlights: pattern),
        ],
      _ when _isChain => [
          _exercise(
              cell,
              trf('Las celdas destacadas forman {name}. Toca una celda donde ahora se pueda tachar {digits}.', {'digits': digits, 'name': _name}),
              [...match.eliminations.keys],
              highlights: pattern),
          _exercise(
              number,
              match.digits.length > 1
                  ? trf('¿Qué dos números permite tachar {name} destacado? Tócalos.', {'name': _name})
                  : trf('¿Qué número permite tachar {name}? Está en las celdas destacadas.', {'name': _name}),
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.nakedSingle => [
          _exercise(cell, tr('Toca una celda que tenga un solo candidato.'),
              [for (final m in all) m.placement!]),
          _exercise(number, tr('¿Qué número va en la celda destacada? Tócalo.'), match.digits,
              highlights: pattern),
        ],
      TechniqueKind.fullHouse => [
          _exercise(cell, trf('Toca la única celda vacía de {unit}.', {'unit': unit}), match.cells),
          _exercise(number, trf('¿Qué número completa {unit}? Tócalo.', {'unit': unit}), match.digits,
              highlights: pattern),
        ],
      TechniqueKind.hiddenSingle => [
          _exercise(cell, trf('¿En qué celda de {unit} va el {digit}? Tócala.', {'digit': digit, 'unit': unit}), match.cells,
              highlights: zone),
          _exercise(
              number,
              trf('Un número de {unit} solo cabe en la celda destacada. ¿Cuál es?', {'unit': unit}),
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.pointing || TechniqueKind.claiming => [
          _exercise(many, trf('Toca todas las celdas de {unit} donde puede ir el {digit}.', {'digit': digit, 'unit': unit}), match.cells,
              highlights: zone),
          _exercise(
              number,
              trf('Las celdas destacadas encierran un número y permiten tacharlo en el resto de {target}. ¿Cuál?', {'target': target}),
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.nakedPair ||
      TechniqueKind.nakedTriple ||
      TechniqueKind.nakedQuad => [
          _exercise(many, trf('Toca las {size} celdas de {unit} que forman {name}.', {'name': _name, 'unit': unit, 'size': size}), match.cells,
              highlights: zone),
          _exercise(
              number,
              trf('¿Qué números se tachan del resto de {unit} gracias a las celdas destacadas?', {'unit': unit}),
              match.digits,
              highlights: pattern),
        ],
      TechniqueKind.hiddenPair ||
      TechniqueKind.hiddenTriple ||
      TechniqueKind.hiddenQuad => [
          _exercise(many, trf('Toca las {size} celdas de {unit} que forman {name}.', {'name': _name, 'unit': unit, 'size': size}), match.cells,
              highlights: zone),
          _exercise(number, trf('¿Qué {size} números quedan reservados en las celdas destacadas?', {'size': size}),
              match.digits,
              highlights: pattern),
        ],
      _ => [
          _exercise(many, trf('Toca las {size} celdas que forman {name} del {digit}.', {'digit': digit, 'name': _name, 'size': size}), match.cells),
          _exercise(number, tr('¿Qué número permiten tachar las celdas destacadas?'), match.digits,
              highlights: pattern),
        ],
    };
  }
}
