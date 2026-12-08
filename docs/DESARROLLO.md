# Guía de desarrollo

App de Sudoku con Flutter y un pipeline en Python que genera y audita los tableros
según las técnicas humanas necesarias para resolverlos.

## Estructura

```
flutter_app/    → App Flutter (UI, partida, campaña, economía, estadísticas)
tools/          → Pipeline Python (generación, solver humano, auditoría)
docs/           → Informes, arquitectura y economía
```

Estado y decisiones del trabajo de limpieza: `informe-limpieza.md`.

## Ejecutar la app

```bash
cd flutter_app
flutter pub get
flutter run
```

## Verificar todo

Desde la raíz del repositorio (aún no existe el script único; se añade en la Fase 5):

```bash
cd flutter_app && flutter analyze && flutter test
python tools/economy/audit_boards.py
python tools/economy/audit_economy.py
python -m unittest tools/economy/test_economy_model.py
python tools/check_duplicates.py
```

## Tableros

Los tableros viven en `flutter_app/assets/boards/{difficulty}/` (easy, intermediate, hard,
expert, evil, mythic) y en `flutter_app/assets/boards/campaign/stage_XX/`. Cada carpeta debe
estar declarada en `flutter_app/pubspec.yaml`; hay un test que lo comprueba.

### Generar (`tools/master_generator`)

Cada script genera un dataset completo y escribe en `flutter_app/assets/boards/`.
Se ejecutan desde la raíz del repositorio.

> **Cuidado, sobrescriben.** `generate_easy/intermediate/hard/expert/evil` solo se saltan los
> tableros listados en su checkpoint (`tools/master_generator/checkpoints/`); sin checkpoint
> regeneran el dataset entero y pisan los archivos con el mismo id. Solo `generate_mythic`
> omite los tableros que ya existen en disco. Para reemplazar un único tablero usa
> `replace_board.py` (más abajo).

```bash
python tools/master_generator/scripts/generate_easy.py
python tools/master_generator/scripts/generate_mythic.py
python tools/master_generator/scripts/generate_campaign_stage5.py   # mundos 5 a 10: stage5 ... stage10
```

Regenerar un solo tablero evil o mythic (conserva id y posición, exige un puzzle único):

```bash
python tools/master_generator/scripts/replace_board.py evil 912
python tools/master_generator/scripts/replace_board.py mythic 442
```

> `tools/generator/generate.py` **borra** las carpetas de dificultad antes de regenerar.
> No lo ejecutes sobre los tableros actuales.

### Auditar

```bash
python tools/check_duplicates.py            # puzzles duplicados entre dificultades
python tools/economy/audit_boards.py        # solución válida, pistas, duplicados, pubspec
python tools/dead_code_report.py            # archivos y símbolos Dart sin referencias
```

Los informes históricos del generador están en `tools/generator/reports/`.

## Clasificación por técnicas

| Dificultad | Técnicas requeridas |
|---|---|
| Easy | Naked/Hidden Singles |
| Intermediate | Naked/Hidden Pairs, Triples |
| Hard | Pointing Pairs, Box-Line Reduction |
| Expert | X-Wing, Swordfish |
| Evil | XY-Wing, Forcing Chains |
| Mythic | Forcing Chains, Nishio |

## Campaña

10 mundos definidos en código (875 niveles). Los mundos 1 a 4 tienen tableros; los mundos 5 a 10
se muestran como «Próximamente» hasta que se generen sus tableros.

## Legacy

El frontend original (LibGDX/Java) está archivado en `legacy_archive/` (ignorado por git).
Flutter es la UI definitiva.
