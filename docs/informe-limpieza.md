# Informe de limpieza y economía

Rama: `chore/limpieza-economia` (creada desde `main` @ `33fd0c9`).

## Decisiones del dueño

| # | Decisión | Resultado |
| --- | --- | --- |
| 1 | `legacy_archive/` | Pendiente (no se toca; ya está en `.gitignore`) |
| 2 | Variantes de Sudoku y `WorldMusicProfile` | Eliminar hasta que existan |
| 3 | `assets/boards/` en la raíz (borrados) | Confirmado el borrado; la copia vive en `flutter_app/assets/boards/` |
| 4 | Voseo → español neutro | Pendiente |
| 5 | Misiones diarias | 3 por día (verificado: `generateDailyMissions` usa `.take(3)`) |
| 6 | `hint/` + `smart_hints/` | No se fusionan; solo se mueve `hint_service` a `game/domain/` |
| 7 | 30 tableros extra en `campaign/stage_04` | Se conservan sin tocar |

## Fase 0 — Línea base

### Estado de git al empezar
~12.700 entradas sin commitear: migración de tableros de `assets/boards/` (raíz) a
`flutter_app/assets/boards/`, `boards_backup` y `campaign/mini_*` borrados, `docs/`,
`tools/economy/`, `flutter_app/test/` y cambios de `lib/` sin trackear. Se guardaron en
la rama como 8 commits de línea base (assets, docs, tools, tests, lib) para que el
historial de cada fase quede limpio. Había un `.git/index.lock` huérfano de 0 bytes sin
ningún proceso `git.exe` activo; se eliminó.

### Herramientas
`rg`, `fd`, `bat` y `eza` no están instalados en este entorno Windows (no hay `brew`).
Las búsquedas se hicieron con las herramientas Grep/Glob/Read del entorno y scripts
Python de solo lectura.

### Resultados antes de cambiar nada
- `flutter analyze --no-pub`: 35 issues, 0 errores, 1 warning
  (`unused_import dart:convert` en `frame_catalog.dart:1`) y 34 infos de estilo.
  No se ejecutó `flutter pub get` para no alterar `pubspec.lock`.
- `flutter test --no-pub`: 28 pasan, 9 fallan. Los 9 son del grupo «objetivo de diseño»
  (shop 2, wallet 2, wheel 3, level_rewards 2). Ningún test de «funcionamiento actual» falla.
- `audit_boards.py`: 9 FALLA, 1 AVISO (2 duplicados, `stage_04` sin declarar,
  mundos 5–10 sin tableros, `.checkpoint.json` en mythic).
- `audit_economy.py`: 10 OK / 21 FALLAN.
- `python -m unittest tools/economy/test_economy_model.py`: 11 OK.

### Hallazgos de la auditoría de código
- Sin importadores: `world_map_screen.dart`, `boss_victory_card.dart`, `streak_flame.dart`,
  `core/audio/audio_helper.dart`, `core/theme/theme_manager.dart`.
- `CampaignBoardRepository` se usa (wrapper de `BoardRepositoryV2`, solo `game_provider.dart:190`).
- Dependencia `animations`: cero referencias.
- Nivel 326: `rootBundle.loadString` lanza `FlutterError`; se captura en `game_provider.dart:213`
  y muestra «Error loading campaign level».
- Recompensas de misión diaria: se re-sortean en cada `fromJson` y no se acreditan.
- Ruleta: el premio `advanced_notes` da 3 gemas (`wheel_provider.dart:211`).
- `previewReward` de campaña no coincide con la tabla real `_rewardForStage`.

## Fase 1 — Arreglos que bloquean
_(pendiente)_

## Fase 2 — Código muerto
_(pendiente)_

## Fase 3 — Orden de la arquitectura
_(pendiente)_

## Fase 4 — Economía
_(pendiente)_

## Fase 5 — Tests y verificación continua
_(pendiente)_

## Fase 6 — Documentación y cierre
_(pendiente)_

## Qué no se pudo probar
_(se completa al final; hasta ahora nada se ejecutó en emulador ni dispositivo)_
