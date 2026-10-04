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

### Fase 4a — Base de la economía

Alcance: lo que necesitan el resto de agentes para construir encima (config central, rareza
única, precios de marcos, cartera y consumibles, tienda). No incluye XP, recompensas de nivel,
misiones, ruleta, racha diaria, jefes ni los efectos en partida de los consumibles nuevos.

**Qué cambió**

1. **`EconomyConfig`** (`features/economy/domain/economy_config.dart`). Commit de refactor puro: los
   valores *actuales* dispersos pasan a constantes con nombre y todo lo demás las lee de ahí
   (`_awardCoins`, `campaign_provider`, `progression_provider`, `daily_mission`, `xp_calculator`
   —solo las tablas base/tiempo/tope—, `roulette_modal` —packs de giros— y `shop_catalog`/`wallet`).
   `RewardRange(min, max)` (inclusivo) reproduce exactamente `min + rng.nextInt(max-min+1)`, así que la
   secuencia del generador aleatorio no cambia. El test `economy_config_test.dart` fija los valores.
   La tabla de premios de la ruleta (pesos, importes) y los bonus de XP no se movieron a propósito:
   los reescriben los agentes de ruleta y XP.
2. **Rareza única** (`lib/shared/rarity.dart`: `Rarity { common, rare, epic, legendary, mythic }`,
   con `label`, `labelShort`, `color`, `glowColor`, `assetDirectory`, `Rarity.fromName`). Se eliminaron
   `AvatarRarity` y la `Rarity` de fondos; avatares, marcos de avatar y fondos usan la compartida.
   Los fondos ya admiten `mythic` (el catálogo aún no tiene ninguno). Las rutas de assets no cambian
   (mítico = carpeta `premium` en avatares/marcos; los fondos usan `rarity.name`) y se fijan con
   `test/cosmetics/rarity_assets_test.dart`, que además comprueba que cada fondo existe en disco.
   Commit aparte (comportamiento): colores del spec (#9E9E9E, #2196F3, #9C27B0, #FFB300, #E53935).
   `RewardRarity` de la ruleta se conserva (es el tamaño del premio, con niveles `medium`/`jackpot`)
   y queda documentado en el código.
3. **Precios de marcos** del spec 5.4 en `ShopCatalog` **y** en `AvatarFrameCatalog` (el precio estaba
   duplicado en los dos sitios; un test los mantiene iguales). Avatares sin cambios. Catálogo completo
   avatares + marcos = **31.900 gemas** (test `cosmetic_prices_test.dart`; los avatares reales cuestan
   16.650 y los marcos 15.250, así que coincide con el spec sin discrepancia).
4. **Cartera y consumibles.** `ConsumableType` (8 tipos, con nombre en español y tope),
   `ShopConsumable` con `tokenCost` **o** `gemCost` (un `assert` impide ambos), `Wallet` con un campo por
   consumible nuevo (`errorCheckConsumables`, `eagleEyeConsumables`, `errorShieldConsumables`,
   `timeFreezeConsumables`, `reviveConsumables`). `fromJson` lee datos viejos: campos nuevos en 0,
   clave `souls` como gemas, contadores negativos a 0. Precios y topes del spec 5.3 (pista 8/32/90 y
   tope 30; nota 3/24 y 15; protector 60/150 y 3; revisar errores 6 y 10; ojo de águila 4 y 10;
   escudo 12 gemas y 5; congelar 10 gemas y 5; revivir 25 gemas y 3).
   **Política de tope:** la *compra* se rechaza si `tenidos + cantidad > tope` (nunca se cobra por unidades
   que se perderían; el jugador con 28/30 pistas no puede comprar el pack x5 pero sí 1 suelta). Las
   *recompensas* (`addConsumable`) se recortan al tope. La comprobación de tope va antes que la de saldo.
5. **Tienda** (`shop_screen.dart` pasa de 881 a 146 líneas; widgets en `presentation/widgets/`). Una
   tarjeta por consumible con barra «tenidos/tope», insignia LLENO, un botón por oferta (suelta y
   packs, con % de ahorro), icono de la moneda con la que se paga y precio. Las ofertas sin saldo o sin
   espacio se ven atenuadas y, al tocarlas, no compran: explican el motivo (`ShopMessages`). Las
   compras confirman con un snackbar. Las tres tarjetas de cosméticos comparten un widget y usan los
   colores/etiquetas de `Rarity`. Se quitó la sección «INVENTARIO» porque cada tarjeta ya muestra
   tenidos/tope. Textos existentes sin reescribir (voseo/tuteo pendiente); los nuevos son neutros.
6. **Condición de carrera en `WalletNotifier`:** `build()` lanzaba la carga sin esperarla, de modo que
   un cambio hecho justo al arrancar podía pisarse. Ahora hay `ready` y todos los métodos que
   modifican la cartera lo esperan.

**API para los otros agentes**

- `WalletNotifier.addConsumable(ConsumableType, int)` → `Future<int>` (unidades realmente añadidas,
  recortado al tope); `consumeConsumable(ConsumableType)` → `Future<bool>`;
  `buyConsumable(ShopConsumable)` → `PurchaseOutcome { success, insufficientFunds, inventoryFull }`.
  Los métodos antiguos (`addHints`, `consumeHint`, `addAdvancedNotes`, `addStreakShield`, …) siguen ahí
  y delegan en los nuevos.
- `Wallet.countOf(type)` / `withConsumable(type, n)`; `ConsumablePurchase.space/check/apply`.
- `EconomyConfig` (precios, topes, rangos de recompensa, tiers de racha perfecta, packs de giros).
- `Rarity` en `lib/shared/rarity.dart`.

**Evidencia**

- `flutter test --no-pub`: antes 42 OK / 9 FALLAN; ahora 151 OK / 5 FALLAN. Los 5 son de otros
  alcances: ruleta (3: «Intentar de nuevo» ≤ 10 %, premio máximo, valor esperado) y recompensas de
  nivel (2: hito cada 10 niveles y nivel 100). Los 4 «objetivo de diseño» de tienda y cartera pasan.
- `flutter analyze --no-pub`: 28 issues (0 errores, 0 warnings), igual que la línea base.
- `audit_economy.py`: antes 10 OK / 21 FALLAN; ahora 17 OK / 14 FALLAN. Pasan marcos/avatares 1.0–2.0x,
  catálogo 31.900, ≥ 8 consumibles, consumible con gemas, tope de pistas ≥ 30, cartera con 8 tipos,
  una sola rareza y fondos con `mythic`. Los 14 que fallan son de XP, recompensas de nivel, ingresos
  (fichas por partida, racha diaria, misiones), ruleta, jefes y `economy-audit.md`.
- `tools/economy/audit_economy.py` se tuvo que adaptar (lee el código con expresiones regulares):
  ahora lee topes y tablas de XP desde `economy_config.dart`, trata `RewardRarity` como concepto
  aparte y comprueba la rareza de fondos en `shared/rarity.dart`. El check «fichas por partida no
  fijas en 1» ahora busca `gameBaseTokens` en `_awardCoins` (si no, habría pasado en falso).
- Tests nuevos: configuración, rareza y rutas de assets, precios de cosméticos, tipos de consumible,
  reglas de compra (fichas, gemas, saldo justo, saldo insuficiente, tope, pack que desborda),
  proveedor de cartera con `ProviderContainer` + `SharedPreferences.setMockInitialValues`
  (persistencia, compras seguidas, JSON de la versión anterior), mensajes y widgets de la tienda
  (incluida una pantalla de 320 px de ancho sin overflow).

**Riesgos y puntos a vigilar**

- Las tarjetas de marcos de tablero (`FrameSkin`) y los logros siguen usando rareza como `String`
  (hay carpetas/valores como `uncommon` que no existen en `Rarity`); no se migraron.
- No existen assets de fondos míticos: la ruta saldría `assets/cosmetics/backgrounds/mythic/…` y esa
  carpeta no existe ni está declarada (hoy hay una `backgrounds/premium/` vacía y sin declarar).
- Las recompensas que superan el tope se pierden en silencio (`addConsumable` recorta). La ruleta,
  que da pistas, y los hitos de nivel (p. ej. 15 pistas con tope 30) deberían avisar al jugador.
- «Congelar tiempo» dice «60 segundos» en la descripción; falta una constante en `EconomyConfig`
  para el efecto real cuando se implemente.
- La ruleta sigue dando 3 gemas por «notas avanzadas» (`wheel_provider.dart`); le toca al agente de ruleta.

**Qué NO se pudo probar:** nada de esto se ejecutó en un emulador o dispositivo. La lógica y los
widgets se probaron con `flutter test` (incluyendo la pantalla completa de la tienda) pero no se vio el
aspecto real (animaciones, colores sobre el tema, fluidez al desplazarse), ni el flujo con el modal de
desbloqueo de cosméticos tras comprar.

## Fase 5 — Tests y verificación continua
_(pendiente)_

## Fase 6 — Documentación y cierre
_(pendiente)_

## Qué no se pudo probar
_(se completa al final; hasta ahora nada se ejecutó en emulador ni dispositivo)_
