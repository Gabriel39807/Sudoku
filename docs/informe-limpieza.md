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

1. **`stage_04` declarado en `pubspec.yaml`.** Sin esto los niveles 226–325 no se empaquetaban.
   Test nuevo `test/game/board_assets_declared_test.dart` (falla sin el arreglo, pasa con él):
   toda carpeta de `assets/boards/` con JSON debe estar declarada.
2. **Duplicados reemplazados.** `evil_0912` (era idéntico a `mythic_0065`) y `mythic_0442`
   (idéntico a `mythic_0241`) se regeneraron con el pipeline real de los datasets
   (`tools/master_generator/variants/{evil,mythic}_9x9.py`) mediante el script nuevo
   `tools/master_generator/scripts/replace_board.py`, conservando id, tramo y `level_index`.
   Se rechaza cualquier puzzle cuyo contenido ya exista en otra dificultad.
   `audit_boards.py` ya no reporta duplicados.
   - Nota: `tools/generator/target_generator.py` **no sirve** para evil/mythic (sus perfiles no
     definen `min_clues`/`max_clues` y lanza `KeyError`), por eso no se usó.
   - Nota: los ~16 scripts `master_generator/scripts/generate_*.py` siguen escribiendo en la
     ruta antigua `assets/boards/` de la raíz y guardan su checkpoint dentro de los assets.
     Pendiente para la limpieza de `tools/` (Fase 2).
3. **`.checkpoint.json` eliminado** de `assets/boards/mythic/` y añadidos a `.gitignore`
   `.checkpoint.json` y `generator_checkpoint_*.json`.
4. **Mundos 5–10 «Próximamente».** `CampaignStage.comingSoon` (`datasetStage > 4`) es la única
   fuente de verdad; la definición de los mundos no se tocó.
   - `CampaignProgress.isUnlocked` ya no desbloquea niveles de mundos futuros aunque
     `currentLevel` sea 326; `reachedAvailableContent` indica que se terminó el mundo 4.
   - `CampaignScreen`: los mundos futuros muestran solo la cabecera con la insignia «PRÓXIMAMENTE»
     (sin 100 tiles bloqueados). `CampaignShellScreen._onContinue`: no avanza a un mundo futuro.
   - Menú: tras el nivel 325 el botón principal pasa a «CAMPAÑA AL DÍA · Nuevos mundos ·
     Próximamente» y abre la campaña, en vez de intentar cargar el nivel 326 (que fallaba con
     «Error loading campaign level»). Tests: `test/campaign/coming_soon_stages_test.dart`.
5. **Test de carga de campaña.** `test/game/campaign_boards_load_test.dart` recorre los niveles
   1–325 con `BoardRepositoryV2.loadCampaignBoard`, comprueba que cada tablero es coherente y que
   el mapeo de mundos del repositorio coincide con `CampaignStage`. Comprobado en rojo quitando
   `stage_04` del pubspec (falla desde el nivel 226).

Verificación de fase: `flutter analyze` 35 issues (igual que la línea base, ningún issue nuevo);
`flutter test` solo falla el grupo «objetivo de diseño» (9 tests, como antes);
`audit_boards.py`: 6 FALLA (los mundos 5–10, planificados), 0 avisos.
**No probado:** la interfaz en un emulador o dispositivo (insignia, botón del menú); solo
se verificó la lógica con tests y `flutter analyze`.

## Fase 2 — Código muerto

Método: `tools/dead_code_report.py` (nuevo, solo lectura) lista archivos de `lib/` que nadie importa y
símbolos de primer nivel con una sola aparición; cada candidato se verificó además por importación y
por símbolo con búsqueda de texto en `lib/` y `test/`. `flutter analyze` con las reglas por defecto.

### Eliminado (evidencia: cero referencias fuera del propio archivo)
| Elemento | Evidencia |
| --- | --- |
| `campaign/presentation/world_map_screen.dart` (1034 líneas) | Sin importadores; el router usa `campaign_screen.dart`. Símbolos (`WorldMapScreen`, `_MapHeader`, …) sin uso externo |
| `campaign/presentation/boss_victory_card.dart` | `BossVictoryCard`: 0 referencias |
| `challenge/presentation/streak_flame.dart` | `StreakFlame`, `StreakFlameHero`: 0 referencias |
| `core/audio/audio_helper.dart` | `Audio`: 0 referencias |
| `core/theme/theme_manager.dart` | `themeBackgroundProvider`, `themePaletteProvider`: 0 referencias |
| `WorldMusicProfile` (`adventure_content.dart`) | Solo se usaba a sí misma; decisión 2 del dueño |
| `SudokuVariantType` (`adventure_content.dart`) y `VariantBossType` (`campaign_level.dart`) | Solo se usaban a sí mismas; apuntaban a `assets/cosmetics/variants/`, que no existe; decisión 2 |
| `fragmentsForStage`, `TutorialStep`, `pickWeightedReward` | Una sola aparición (su declaración). `pickWeightedReward` duplicaba `pickWeightedIndex` |
| `campaign/data/campaign_board_repository.dart` | Wrapper de una función; se reemplazó por `BoardRepository.campaignStageForLevel/levelIndexInStage` (mapeo verificado por test contra `CampaignStage`) |
| Dependencia `animations` | 0 imports en `lib/` y `test/` |
| Import `dart:convert` en `frame_catalog.dart` | Warning `unused_import` del analizador |
| `debugPrint` de trazas en `video_frame_widget.dart`, comentario `// FUTURE` en `board_theme.dart` | Ruido de depuración; se conserva el `debugPrint` de errores |
| `exports/puzzles.json` (585 bytes) | Salida generada por `master_generator export`; nadie la consume. `exports/` queda en `.gitignore` |
| `generator_checkpoint_*.json` (6) | Estado transitorio; se dejaron de versionar y están en `.gitignore` |

### Renombrado / unificado
- `BoardRepositoryV2` → `BoardRepository` (`board_repository_v2.dart` → `board_repository.dart`, `git mv`).
- `tools/generator/*.json|*.md` (informes) → `tools/generator/reports/`; los scripts que los escriben
  ya apuntan a esa carpeta.
- Los scripts `tools/master_generator/scripts/generate_*.py` escribían en el `assets/boards/` **antiguo** de
  la raíz y dejaban su checkpoint dentro de los assets; ahora escriben en `flutter_app/assets/boards/` y
  guardan el checkpoint en `tools/master_generator/checkpoints/`.

### Corregido de paso
- Carpeta `assets/cosmetics/backgrounds/premium/` declarada en `pubspec.yaml` pero vacía: git no versiona
  carpetas vacías, así que en un clon limpio el build falla. Se quitó la declaración y se añadió un test
  (`test/game/asset_declarations_test.dart`) que exige que toda carpeta declarada exista y tenga archivos.
- README: comandos reales (el anterior citaba `create_mock_boards.py`, que no existe) y aviso de que los
  generadores de `easy` a `evil` sobrescriben tableros si no hay checkpoint.

### Se decidió NO tocar (y por qué)
- **`legacy_archive/`**: decisión 1 sin responder; ya está en `.gitignore`.
- **`chest_modal.dart`, `codex_unlock_screen.dart`, `world_background.dart`, `world_completion_screen.dart`**:
  quedaron sin importadores al borrar `world_map_screen.dart` (eran su única entrada), es decir, las pantallas de
  cofres, códice y mundo completado **no son alcanzables desde el router hoy**. Son contenido planificado y la
  economía de cofres (Fase 4) depende de su lógica de dominio (`WorldChest`), así que se conservan a la espera
  de decisión del dueño.
- **`gameplay_overlay_guard.dart`**: la auditoría previa lo daba por muerto; sí se usa (`game_exit_dialog.dart`).
- **Lectura de la clave `souls`** en `wallet.dart`: compatibilidad con partidas guardadas (regla 8).
- **Assets**: los 24 audios, 20 cosméticos, 5 vídeos y 6 imágenes de dificultad están referenciados por
  ruta o por nombre; no se borró ninguno. Las carpetas `assets/cosmetics/avatars/` y `avatar_frames/` están
  vacías y sin declarar (las rutas de avatares se arman con `rarity.assetDirectory`, sin archivos aún).
- **`tools/generator/target_generator.py`**: no funciona para evil/mythic (`KeyError: 'min_clues'`); no se usa
  para los datasets actuales. Se deja documentado; su retirada queda como pendiente.
- **`wheel_provider.dart:211`**: el premio «notas avanzadas» da 3 gemas. Es comportamiento, no código muerto: se
  corrige en la Fase 4 (ruleta).

Verificación de fase: `flutter analyze` 28 issues (0 errores, 0 warnings; bajó de 35 al quitar código muerto);
`flutter test`: solo fallan los 9 tests «objetivo de diseño»; `audit_boards.py` 6 FALLA (mundos 5–10) y 0 avisos;
`check_duplicates.py`: 5500 puzzles únicos.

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
