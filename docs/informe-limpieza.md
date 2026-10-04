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

### Fase 4b — XP, ingresos, niveles y misiones

Alcance: XP por partida (5.2), ingresos por partida (5.1), subir de nivel y hitos (5.1 + 5.5), misiones
diarias (5.7) y la pantalla de victoria. No incluye la racha diaria, la campaña, los cofres ni los efectos
en partida de los consumibles nuevos.

**Qué cambió**

1. **XP (5.2).** `XpCalculator.fromStats(XpInput)` es una función pura con la fórmula exacta
   `round(base × max(0,25, m))`. Se quitaron los topes por dificultad (`xpMaxByDifficulty`) y los bonus
   planos de filas/columnas/bloques. Bases 40/65/100/150/220/330; la curva de nivel no cambió. Los 18 valores
   de la tabla del spec están en `test/progression/xp_calculator_test.dart`. Redondeo: el modelo en Python usa
   `round()` (mitades al par) y la tabla del spec sale de ahí (p. ej. experto con 1 error = 142, no 143), así
   que la función redondea mitades al par sobre el mismo `double` para que juego y modelo coincidan en los 18
   valores. Una dificultad desconocida (`daily`, el reto diario) se paga como `easy`, igual que antes.
2. **Ingresos por partida (5.1).** `GameRewardCalculator.compute(GameRewardInput, Random)`
   (`economy/domain/game_reward_calculator.dart`) devuelve `GameReward {gems, tokens, xp, perfect, xpResult,
   dailyBonusApplied, firstWinBonusApplied}`. Fichas fijas por dificultad (2/3/4/6/8/12; reto diario 10) y
   +1 ficha segura en partida perfecta; se quitaron las tiradas al azar del 10 % y del 25 %. Gemas sin cambio
   (rango + 20 % perfecta / + 15 % sin errores + multiplicador de la racha de victorias perfectas).
   `GameNotifier._checkWin` solo aplica el resultado a la cartera y a `addXp`. Se conservaron el ×1,20 del reto
   diario y el ×1,30 de la primera victoria del día (existían antes); se aplican una sola vez, en ese orden.
3. **Pistas.** `useHint` y `_revealCell` incrementaban `usedHints` (cada pista contaba doble) y
   `session.hintsUsed` nunca se actualizaba, así que `GameResult`/estadísticas/«perfecta» ignoraban las pistas.
   Ahora una pista cuenta una vez y `usedHints` y `session.hintsUsed` van iguales. Además el contador de
   pistas gratis bajaba de 0 a −1 al gastar una pista de la cartera, y −1 significa «ilimitadas»: el resto de la
   partida las pistas eran gratis. Ahora se queda en 0. Reiniciar el tablero también pone `hintsUsed` a 0.
   Consecuencia visible: las estadísticas y el logro «sin pistas» ahora ven las pistas de verdad.
4. **Subir de nivel (5.1).** `LevelRewardGranter` paga por cada nivel ganado 10/15/20 gemas (2–24 / 25–49 /
   50+) y 10/15 fichas (hasta 49 / 50+), también en saltos de varios niveles. `PlayerLevelNotifier.addXp` sigue
   devolviendo el número de niveles (la campaña y las lecciones no cambian) y deja el detalle en `lastGrants`.
5. **Hitos de nivel (5.5).** Tabla hasta el nivel 100 en `level_rewards.dart` y se otorgan de verdad:
   consumibles con `addConsumable`, giros con `WheelStorage.addExtraSpins`, y avatares, marcos y fondos
   desbloqueados en sus inventarios (persistidos). Cada hito se reclama una sola vez (niveles reclamados en
   `progression_claimed_milestones`, guardados antes de entregar). Los jugadores que ya estaban por encima de un
   hito reciben los que les faltan una sola vez, al cargar. El cosmético concreto es el primero de esa rareza
   que el jugador no tiene; si ya los tiene todos recibe el 35 % del precio en gemas
   (`EconomyConfig.duplicateCosmeticRefund`). Los fondos se desbloquean por nivel: raros 4 y 8, épicos 12, 18 y
   25, legendarios 35, 50, 65 y 80 (antes 2–30). Esto también corre cuando el XP viene de misiones o lecciones.
   El overlay de subida de nivel lista lo que se otorgó de verdad (gemas, fichas, objetos, giros; «inventario
   lleno» si el tope recortó), y cada cosmético sale con su propia pantalla de desbloqueo.
6. **Misiones diarias (5.7).** Las recompensas ya no se vuelven a sortear en el constructor (cambiaban en cada
   `copyWith` y en cada carga y nada las pagaba). Ahora se derivan del día y del id con un generador de semilla
   fija, se guardan (`xpReward`, `gemsReward`, `tokensReward`, `rewardClaimed`) y se leen de forma compatible
   con datos viejos. Fichas 5/8/12/20 por dificultad. Se pagan una vez (gemas + fichas + XP) al completar la
   misión; el XP puede subir de nivel. `MissionNotifier` tiene `ready` y `updateProgressBatch` (una partida
   actualiza todas sus misiones en una sola llamada y se paga junto). El menú muestra XP, gemas y fichas.
7. **Pantalla de victoria.** Nueva tarjeta «RECOMPENSAS» con XP, gemas y fichas de la partida (cuenta
   animada), la nota de partida perfecta, los niveles subidos con lo que dieron y las misiones completadas con lo
   que pagaron. El desglose de XP usa los modificadores reales de la fórmula. En campaña no se muestra la
   tarjeta (la campaña paga con su propia tabla).
8. **Escrituras tras la carga.** `PlayerLevelNotifier`, `MissionNotifier` y los inventarios de avatares y fondos
   exponen `ready` y sus escrituras lo esperan (mismo patrón que la cartera): ya no se puede pisar el progreso
   guardado con un `addXp` temprano ni perder la primera victoria de la sesión por misiones sin cargar.

**API para los otros agentes**

- Gancho de la racha diaria (por partida): `dailyStreakBonusProvider`
  (`economy/application/daily_streak_bonus_provider.dart`, `Provider<DailyStreakBonus>`) devuelve hoy
  `DailyStreakBonus.none`. `DailyStreakBonus({double gemFraction = 0, double xpFraction = 0})` (0,05 = +5 %).
  Para activarlo basta con que ese provider lea `streakProvider` y devuelva las fracciones; `GameNotifier` ya
  las pasa a `GameRewardInput.dailyStreakGemBonus` / `dailyStreakXpBonus`.
- `GameNotifier.lastReward` (`GameReward?`), `lastLevelUps` (`List<LevelUpGrant>`), `lastCompletedMissions`.
- `PlayerLevelNotifier.ready`, `.lastGrants`; `LevelRewardGranter.grantLevels(from, to)` y
  `.claimPendingMilestones(level)`; `MissionNotifier.updateProgressBatch(Map<String,int>)` devuelve
  `MissionBatchResult {completed, gems, tokens, xp, levelsGained}`.
- La campaña sigue obteniendo su XP de `CampaignNotifier.completeLevel` (tablas `EconomyConfig.campaign*`) y
  llamando a `addXp`: ahora esa llamada también paga las gemas/fichas del nivel y los hitos. En
  `_checkWin` la rama de campaña no se tocó; solo usa `reward.xp` para `GameResult.xpEarned` (como antes usaba el
  XP del calculador, que no es el XP que la campaña realmente da: queda para el agente de campaña).

**Contradicciones del spec y decisiones (para el dueño)**

- **«Un hito al menos cada 10 niveles hasta el 100»** (5.5) contradice la propia tabla (60 → 75 → 100). Para que
  el test de diseño pase se añadieron dos hitos que no están en la tabla: **65** (fondo legendario, el nivel en
  que el spec desbloquea uno) y **90** (3 escudos de error, igual que el nivel 60). Si no se quieren, hay que
  relajar el test.
- La regla anterior de `audit_economy.py` «una recompensa cada 5 niveles hasta el 50» contradice la tabla
  (30 → 40 → 50); se cambió a «cada 10 niveles hasta el 100», que es la que dice el spec.
- **Fondos legendarios en 40 y 75**: la tabla da un «Fondo Legendario» en esos niveles, pero el spec desbloquea
  los legendarios por nivel en 35/50/65/80 y solo hay 4. Se entrega el primero no desbloqueado (el de 50 llega
  en el 40 y el de 80 en el 75); en 50 y 80 no hay nada nuevo que desbloquear.
- **Fondo Mítico del nivel 100**: no existe ningún fondo mítico ni asset. Se usa el legendario más cercano que
  no tenga el jugador; si los tiene todos (lo normal a nivel 100) no se entrega nada y queda como
  `skippedCosmetics` en el resultado. El avatar mítico (`mythic_aether`) sí existe. No se generó ninguna imagen.
- El tope de inventario recorta las recompensas: el nivel 100 da 5 «revivir» con tope 3, entra 3 (el
  overlay lo dice como «inventario lleno»). Es una discrepancia del spec (5 > tope 3).
- El reto diario se paga como `easy` en XP porque su sesión se llama `daily` (como antes); si debe usar la
  dificultad real del tablero hay que pasar `currentContext.dataset`.

**Evidencia**

- `flutter test --no-pub`: antes (inicio de la fase) 151 tests, 146 OK y 5 fallaban (3 de ruleta, 2 de hitos de
  nivel); ahora 338 OK, 0 fallan (los de ruleta los arregló el agente de ruleta). Tests nuevos de esta fase: XP
  (29, incluidos los 18 valores del spec), calculador de recompensas (15), pistas (3, comprobado en ROJO contra el
  código anterior: 2 en vez de 1, 4 en vez de 2, −1 en vez de 0), recompensas desde `GameNotifier` (4, con una
  partida real hasta ganar), hitos y niveles (34), misiones (18), fondos por nivel (5), widgets (overlay,
  fichas de recompensa, tarjeta y pantalla de victoria completa; 11).
- `flutter analyze --no-pub`: 28 issues (0 errores, 0 warnings), igual que la línea base.
- `audit_economy.py`: 29 OK / 5 FALLAN de 34 (antes de la fase 17 OK / 14). Pasan XP (4 checks), recompensas de
  nivel (4), fichas por partida, misiones con fichas y ruleta. Siguen fallando: racha diaria (2, fase de racha),
  jefes de campaña (1) y los 2 de `docs/economy-audit.md`. Se adaptó el script (lee el calculador y el
  otorgador en vez de `_awardCoins` y de `addTokens` en el notifier; y la regla de hitos, ver arriba).
- `economy_model.py` vs el juego (jugador regular, 6 partidas/día): gemas por partida 65,6 = 65,6 y fichas por
  partida 25,3 = 25,3 (idénticas). La renta total del modelo es 97,2 gemas, 67,2 fichas y 566 XP; el juego hoy da
  93,1 gemas y 60,3 fichas porque falta la racha diaria (aporta 4,1 gemas y 7,0 fichas por día de media y la
  hace otro agente). XP: el modelo supone que *todas* las partidas tienen 1 error (505 XP de partidas); con la
  mitad de partidas perfectas, que es el supuesto de gemas y fichas, el juego da 625 (+24 %). Además el juego
  suma el ×1,30 de la primera victoria del día y el ×1,20 del reto diario, que el modelo no tiene. Las misiones
  del juego pagan más XP que los 60 del modelo (media de 49 por misión, unos 148 por tres misiones completadas)
  y más fichas/gemas (30,8 fichas y 25,1 gemas por tres misiones si se completan todas, contra 25 y 18,5 del
  modelo, que supone una fácil, una media y una difícil). No se tocó el modelo.

**Riesgos y qué NO se pudo probar**

- Nada se ejecutó en emulador ni dispositivo: la tarjeta de recompensas, el overlay de nivel y el menú de
  misiones se probaron con widget tests (incluida la pantalla de victoria completa y 320 px de ancho sin
  overflow), pero no se vio el aspecto real, las animaciones ni el flujo completo con los diálogos de
  desbloqueo encadenados.
- Los giros de ruleta de los hitos se guardan en `WheelStorage`; si la pantalla de la ruleta ya estaba en
  memoria no se refresca hasta que lee el almacenamiento.
- Las subidas de nivel por lecciones de la academia pagan los hitos pero no muestran el overlay
  (`lesson_screen.dart` ignora el resultado de `addXp`).
- Jugadores que ya habían superado hitos reciben todo de golpe y en silencio al primer arranque (sin overlay,
  para no encadenar 11 pantallas); los hitos se ven en el inventario.
- Los hitos que otorgan pistas cuando el jugador ya tiene muchas se recortan al tope (se informa en el
  overlay de la subida de nivel, no en el arranque con pagos atrasados).
- Una misión ya completada hoy con la versión anterior se paga una vez al cargar (nunca se había pagado).
- `EconomyConfig.duplicateCosmeticRefund` (0,35) lo puede necesitar también el agente de cofres: es la misma
  regla del spec 5.4; hay que reutilizarla en vez de declarar otra.

### Fase 4c — Ruleta

Alcance: `lib/features/wheel/**`, los tests de la ruleta y las constantes de ruleta de `EconomyConfig`.

**Qué cambió**

1. **Precios de giro** 15 / 50 / 110 fichas por 1 / 4 / 10 giros (antes 5 / 15 / 30), en
   `EconomyConfig.wheelTokenSpinPacks`. El texto «~N% eficiencia» de las tarjetas pasó a «Ahorras N%»
   (17 % el pack de 4 y 27 % el de 10 frente a comprar giros sueltos).
2. **Tabla de premios** en `EconomyConfig.wheelPrizes` (17 segmentos, peso total 121): fichas 5/10/20/40/75
   (14/12/8/3/2), gemas 2/5/10/15 (14/12/8/4), pistas 1/2/3 (12/7/3), notas avanzadas 1/2 (5/2), x2 (3),
   giro gratis (4) e «Intentar de nuevo» (8 = 6,6 %). Valor esperado: 5,12 fichas + 1,88 gemas por giro.
   `wheel_reward.dart` construye los segmentos a partir de esa tabla; ahí quedan solo icono, etiqueta en
   español, rareza del premio y color. `pickWeightedIndex({random})` acepta un `Random` para tests con semilla.
   El orden de la tabla es el orden en la rueda, con los tipos intercalados para que dos vecinos no compartan color.
3. **Premios que dan lo que dicen.** Error corregido: las notas avanzadas daban 3 gemas
   (`wheel_provider.dart`). Ahora pistas y notas van al inventario con `addConsumable`.
   `claimReward` devuelve un `WheelClaim` con lo que pasó de verdad (cantidad entregada, multiplicador,
   compensación y un texto `notice` en español que muestra el popup).
4. **Inventario lleno (decisión).** `addConsumable` descarta lo que pasa del tope. En vez de perderlo en
   silencio, lo que no cabe se compensa en fichas al precio de tienda (`hintTokenCost` = 8 por pista,
   `advancedNoteTokenCost` = 3 por nota), que es justo el valor con el que `economy_model.py` calcula el
   retorno de la ruleta, así que el balance no cambia. El popup avisa: «Tu inventario de pistas está lleno.
   Recibes +24 tokens a cambio.» o «Solo cupieron 1 de 3 pistas…». Alternativa descartada: perderlo con aviso
   (castiga al jugador que ahorra pistas) o dar gemas (cambia el valor).
5. **Qué hace «x2» (decisión).** Antes daba +1 gema y +1 ficha, que no es un x2. Ahora el premio x2 deja
   armado un multiplicador guardado en `wheel_double_next` (clave nueva; si falta, falso, así que los datos
   guardados antiguos cargan): el **siguiente** premio con cantidad (fichas, gemas, pistas, notas, giro gratis)
   se duplica y el x2 se gasta. «Intentar de nuevo» no lo gasta (sigue activo); otro x2 no se acumula
   (no es x4) pero tampoco se pierde. Con x2 y el inventario casi lleno se duplica primero y luego se aplica el
   tope y la compensación. El popup ya muestra el premio duplicado y la cabecera muestra «x2 ACTIVO».
   El x2 no está en la fórmula de 5,1 fichas del modelo (el modelo tampoco lo cuenta), así que sube el
   retorno real un par de puntos; es la lectura más simple de «x2» y no cambia la tabla de la especificación.
6. **Giros guardados.** El tope de 20 giros pasó a `EconomyConfig.wheelMaxStoredSpins` y la compra se rechaza
   entera si no cabe (antes cobraba el pack completo y entregaba menos giros). `buyWithTokens` devuelve un
   `SpinPurchaseOutcome`. El giro gratis (el de cada día y el premio «giro gratis») sí puede pasar del tope.
7. **Giro gratuito diario** intacto. `WheelStorage` recibe dos ganchos de test (`windowIdOverride`,
   `epochOverride`) porque `GlobalTimeService` usa NTP sin timeout y no se puede probar sin red.
8. **Pantalla.** `roulette_modal.dart` pasó de 1213 a 399 líneas, con subwidgets en `presentation/widgets/`
   (commit de refactor aparte, sin cambios de comportamiento). Pintor de la rueda compartido
   (`wheel_painter.dart`) con degradado radial, divisores, borde dorado para jackpot y blanco para raros,
   estrella en el premio de 75 fichas y etiqueta «icono + cantidad» (`x2`, `+1` para giro gratis, solo icono
   para «intentar de nuevo»). La rueda ahora frena con `easeOutCubic` (antes giraba lineal y se detenía de golpe).
   Etiquetas de premios en español (antes «Hint», «Try Again», «x2 Reward»).
   Rareza de premio (`RewardRarity`, se mantiene): fichas 5-10 común, 20 medio, 40 raro, 75 jackpot;
   gemas 2-5 común, 10 medio, 15 raro; pistas 1/2/3 común/medio/raro; notas 1/2 medio/raro;
   x2 raro; giro gratis medio; vacío común.
9. **Error corregido de paso** (`lucky_wheel_screen.dart`): cada giro volvía a registrar el listener de
   estado de la animación, así que a partir del segundo giro `claimReward` se ejecutaba varias veces y el
   premio se pagaba repetido. Ahora hay un solo listener y el premio se cobra una vez por giro.
   Esta pantalla usa el mismo pintor y el mismo popup de resultado que el modal.

**Tests** (71 de ruleta, todos en verde):
`test/economy/wheel_test.dart` (20: pesos y cantidades de 5.6, suma 121, 6,6 %, precios, valor esperado exacto,
muestreo con semilla fija de 200 000 giros con tolerancia, rarezas, etiquetas, colores vecinos, efecto de x2),
`test/economy/wheel_claim_test.dart` (39: cada uno de los 17 premios entrega exactamente lo que muestra con
`ProviderContainer` + prefs simuladas, inventario lleno y parcial, x2 en todos los casos, compra de los tres
packs, límite de giros, giro gratis diario, estado guardado antiguo) y
`test/economy/presentation/wheel_widgets_test.dart` (12: el pintor dibuja los 17 segmentos a tres tamaños,
popup con x2, jackpot, vacío y aviso de inventario lleno, tienda de giros). Los 3 tests «objetivo de diseño»
de `wheel_test.dart` pasan sin cambiar: ya eran coherentes con 5.6 (75 fichas = 5 giros de 15; EV 5,12).
`economy_config_test.dart` pasa a esperar los precios nuevos.
`audit_economy.py`: los 3 ítems de ruleta pasan. Solo se cambió dónde lee la tabla (ahora
`EconomyConfig.wheelPrizes` en vez de `wheel_reward.dart`); los umbrales y los textos «(5 fichas)» /
«hoy un giro cuesta 5» siguen como estaban y quedaron desactualizados (los umbrales siguen siendo válidos).

**Qué no se pudo probar** (no se ejecutó en emulador ni dispositivo): el aspecto real y la fluidez de la
rueda, el tamaño de los textos y emojis sobre cada segmento en pantallas pequeñas (solo se revisó una
captura de test con tipografía de pruebas, sin emojis), el frenado de 4 s, el popup en pantallas bajas, la
sincronización NTP y de conectividad del `WheelNotifier` real (los tests usan un notifier sin red),
y el reinicio diario del giro gratis con el reloj real.

**Pendiente / observado**: si se cierra la app entre el giro y «RECOGER» el premio se pierde (ya era así).
Los botones «Ver anuncio» y «Comprar giros 3 / 10 / 25» del modal son maquetas «próximamente» y no se tocaron.

### Fase 4e — Racha diaria

Alcance: `lib/features/challenge/**` (racha, hub, botón, celebración), `lib/features/economy/application/daily_streak_bonus_provider.dart`,
la tabla de hitos de `EconomyConfig`, `lib/main.dart` (solo el arranque de la racha, los avisos y la celebración) y
las líneas de la racha en `menu_screen.dart` y `stats_screen.dart`. No se tocó campaña, partida, `actions_widget`,
`sudoku_board` ni el provider de aventura.

**Diagnóstico confirmado** (antes de cambiar nada): la sección de recompensas de la racha solo dibujaba 6 tarjetas
(«desbloqueado» si `currentStreak >= días`), los textos no coincidían con la spec 5.1 y `StreakTier.reward`
los contradecía; nadie reclamaba ni entregaba nada. Además: los protectores se gastaban aunque no alcanzaran
para cubrir los días perdidos y la racha se perdía igual; la racha guardada no caducaba (el menú y el hub mostraban el
número viejo hasta la siguiente victoria); los avisos de `main.dart` usaban `ScaffoldMessenger.of(context)` con un
contexto que está *encima* de `MaterialApp.router`, donde no hay `ScaffoldMessenger` (la API lo exige), así que
nunca se mostraban; el hub tenía 3 protectores fijos y `completedToday: false` fijo; el `streakProvider` solo
se cargaba si el menú lo observaba.

**Qué cambió**

1. **Hitos reales** (`EconomyConfig.dailyStreakMilestones`, spec 5.1; las únicas cifras que paga la racha):
   3 d: 15 fichas · 7 d: 30 fichas + 1 protector + 5 % gemas · 14 d: 50 fichas + 25 gemas + 10 % XP ·
   30 d: 100 fichas + 60 gemas + 1 giro + 10 % gemas · 60 d: 200 fichas + 120 gemas + cofre con cosmético Raro o mejor ·
   100 d: 300 fichas + 200 gemas + marco Legendario. `StreakNotifier` decide *cuándo* toca un hito y
   `StreakMilestoneGranter` lo paga (fichas, gemas, protector, giro con `WheelStorage.addExtraSpins`, cosmético).
2. **Una sola vez por hito y por racha.** `claimedMilestones` se guarda dentro del JSON `daily_streak`
   (`{currentStreak, bestStreak, lastDailyDate, claimedMilestones}`; la clave nueva es opcional y el JSON viejo
   carga igual). **El reclamo se guarda ANTES de entregar**: si la entrega falla no se paga dos veces
   (hay un test con un granter que lanza), y un fallo de entrega no rompe la victoria (se registra y sigue).
3. **Protectores todo o nada**: se gastan solo si `protectores >= días perdidos`; si no alcanzan, la racha se
   pierde y **no se gasta ninguno**. Cubierto: 1 protector para 1 día, 3 para 3, 1 para 2 (se pierde y se conserva).
4. **Racha efectiva** (`DailyStreak.effectiveStreak(hoy, shields)`): 0 si faltan días que los protectores no cubren,
   el número guardado si no. Lo usan el botón del menú, el hub, las estadísticas y los bonus pasivos. Se cuentan
   días de calendario (no `Duration.inDays`, que falla en cambios de horario de 23 h) y un reloj puesto hacia atrás
   ya no suma un día.
5. **Bonus pasivos** (`dailyStreakBonusProvider` lee la racha efectiva; `GameNotifier` ya pasaba las fracciones):
   ≥7 d +5 % gemas, ≥14 d +10 % XP, ≥30 d +10 % gemas. Test de integración con la partida real: racha de 14 días →
   XP 195 → 214/215; racha perdida → 195.
9. `StreakNotifier` ahora tiene `ready`, serializa las llamadas (daily + campaña a la vez cuentan una vez),
   espera a la carga antes de mutar y no escribe estado si el contenedor ya se destruyó. `main.dart` lee el
   provider al arrancar. El «hoy» es inyectable (`streakClockProvider`).
6. **Celebración**: al pagar un hito aparece sobre cualquier pantalla (`StreakEventHost` en el `builder` de
   `MaterialApp`, sin navigator) un panel con la llama, «¡RACHA DE N DÍAS!», una fila por cada cosa recibida
   (fichas, gemas, protector, giro, cosmético con su rareza, devolución, bonus) y confeti; suena `streakReward`.
   Se dispara igual desde una victoria del desafío diario y de la campaña porque ambas llaman a
   `StreakNotifier.onDailyWin` (firma intacta); no se editó ningún archivo de campaña. Los eventos
   (`streakEventProvider`) ahora son una **cola**, no un hueco: si una victoria gasta un protector y alcanza un hito,
   se muestran ambos; los hitos de un jugador antiguo se muestran al arrancar aunque ninguna pantalla escuchara aún.
7. **Avisos de protector / racha perdida** (`StreakSnackBarListener`): usan `appScaffoldMessengerKey`
   (`lib/app/scaffold_messenger_key.dart`, pasado a `MaterialApp.scaffoldMessengerKey`), no un contexto superior.
8. **Pantallas** («Racha diaria» en todos lados; «racha perfecta» es la otra): `streak_rewards.dart` lista
   exactamente los 6 hitos de la spec con «RECLAMADO» / «PRÓXIMO» + días que faltan; `streak_timeline.dart`
   pasó a ser el «próximo hito» con barra de progreso y lo que paga; el hub muestra título, estado de hoy
   («Hoy ya sumaste tu día», «Gana hoy…», «Faltaste N días: tus protectores los cubrirán…», «Perdiste tu racha…»),
   protectores reales contra el tope real (`EconomyConfig.maxStreakShields`), bonus activos y `completedToday`
   real; el botón del menú muestra un punto ámbar si la racha sigue viva pero hoy no se ha sumado.
   `StreakTier` ya no tiene el texto `reward` (contradecía la spec) y sus tramos empiezan en los días de hito
   (3, 7, 14, 30), así que la llama crece justo cuando se paga una recompensa.

**Decisiones**

- **Perder la racha reinicia los hitos**: al perderla y empezar otra, `claimedMilestones` se vacía y se pueden
  volver a ganar (3, 7, 14…). Alternativa descartada: pagar cada hito una sola vez en la vida de la cuenta; con ella,
  quien pierde la racha en el día 40 nunca volvería a ver una recompensa por racha. Riesgo conocido: farmear
  hitos perdiendo y rehaciendo la racha; limitado porque cada hito exige días reales consecutivos (3 d = 15 fichas).
- **Jugadores que ya tenían racha**: el JSON viejo no trae `claimedMilestones`; en la primera carga se les paga
  una vez los hitos ya alcanzados *de su racha vigente* (la efectiva; si ya la perdieron no reciben nada) y
  se guarda la lista. Se les avisa con la misma celebración al abrir la app.
- **No se acumulan, se reemplazan**: el 10 % de gemas del día 30 *sustituye* al 5 % del día 7 (no suma 15 %).
  `tools/economy/economy_model.py` no modela estos porcentajes (solo fichas y gemas puntuales), así que no
  desempata; se eligió lo conservador y coherente con la escala de la racha perfecta (×1,05…×1,20, mejor tramo).
  El XP +10 % es único. Los dos viven en `EconomyConfig.dailyStreakGemBonusFor` / `dailyStreakXpBonusFor`.
- **Protector con el inventario lleno** (tope 3): no se pierde; se compensa con el precio de tienda
  (`streakShieldTokenCost` = 60 fichas) y la celebración lo dice («Protector de racha: inventario lleno, +60 fichas a cambio»).
- **Cofre de 60 días**: cosmético al azar *no poseído* de avatares, marcos y fondos con rareza Rara o mejor.
  La rareza se tira con las probabilidades del cofre de jefe de la spec 5.4 sin la parte Común: Raro 55 /
  Épico 35 / Legendario 10 (`EconomyConfig.dailyStreakChestRarityWeights`); si no queda nada sin poseer de esa rareza se
  baja a las otras; si lo tiene todo se devuelve el 35 % (`duplicateCosmeticRefund`) del precio de un avatar o marco
  de la rareza tirada (el más barato; los fondos no tienen precio). Es independiente de los cofres de campaña.
- **Marco de 100 días**: no existe un asset de «marco de racha». Se usa el marco Legendario ya existente
  `frame_phoenix` («Llama de Fénix», 2300 gemas), el que mejor encaja con una racha; si ya lo tiene, otro Legendario
  sin poseer (`frame_dragon`); si tiene los dos, devolución del 35 % del precio de `frame_phoenix` (805 gemas).
  Hay que crear el asset dedicado si se quiere un marco exclusivo de racha.
- **«Recuperar día» del calendario de trofeos** (`trophy_modal.dart`): cobra 20 fichas (o uno gratis) y rejuega el
  desafío de una fecha pasada solo para completar el calendario; `daily_challenge_screen.dart` deliberadamente
  no llama a `onDailyWin` en una recuperación. **No se tocó**: repararía la racha por 20 fichas, un tercio de lo que
  cuesta un protector (60), dejaría sin sentido los protectores y permitiría reconstruir rachas para cobrar hitos.
  Si el dueño quiere que repare la racha, hay que decidirlo aparte con un precio coherente con los protectores.

**Tests** (129 nuevos en `test/challenge/`): `daily_streak_config_test` (12: tabla de la spec, pesos del cofre,
reemplazo del bonus), `daily_streak_test` (17: JSON viejo y nuevo, racha efectiva, protectores, horario de verano),
`streak_provider_test` (32: una sola vez por hito, reinicio tras perderla, jugador antiguo, protector lleno,
cofre y marco con duplicados, el reclamo se guarda antes de pagar, dos victorias a la vez),
`daily_streak_bonus_provider_test` (9) y `streak_bonus_in_game_test` (2, con la partida real),
`streak_progress_test` (8), `streak_tier_test` (3), `streak_rewards_test` (7), `streak_timeline_test` (4),
`streak_hub_test` (13), `streak_button_test` (4), `streak_milestone_celebration_test` (11, incluye de la victoria a la
pantalla) y `streak_snack_bars_test` (7). `flutter test --no-pub`: 571 pasan, 0 fallan al cerrar la fase (a mitad de camino llegó a fallar
`test/game/boss_game_test.dart`, archivo sin versionar del trabajo de jefes de campaña, que no es de esta fase).
`flutter analyze --no-pub`: sin avisos ni infos nuevos en lo tocado (de paso desaparece el info de `main.dart`).
`audit_economy.py`: 31 OK / 3 FALLAN; los 2 ítems de la racha diaria pasan. Se adaptó su regex en un punto:
el pago ya no está en `streak_provider.dart` sino en `streak_milestone_granter.dart`, así que ahora exige
`granter.grant` en el provider y `addGems`/`addTokens` en el granter. Las 3 que fallan son de campaña
(jefes, `economy-audit.md`) y no pertenecen a esta fase.

**Qué no se pudo probar** (no hay emulador ni dispositivo): el aspecto real de la celebración y del hub
(solo hay tests de widget con tipografía de pruebas), el rendimiento del confeti y de los efectos de brillo en
móviles de gama baja, el sonido `streakReward` real, que el `StreakEventHost` quede por encima de todas las
pantallas en un recorrido real (está en el `builder` de `MaterialApp.router`, probado con un `MaterialApp` de
test), el cambio de día con la app abierta y un cambio de zona horaria real.

**Pendiente / observado**
- «Hoy» sale del reloj del dispositivo (`DateTime.now()`), igual que antes: adelantar el reloj un día suma racha y
  cobra hitos. La ruleta usa hora de servidor NTP; si se quiere cerrar este agujero hay que usar `GlobalTimeService`.
- Si la app queda abierta pasada la medianoche, el menú sigue mostrando «hoy ya sumaste» hasta que algo reconstruya
  el provider efectivo (un cambio de racha o de protectores).
- Sospecha sin verificar fuera de esta fase: `RewardOverlayWidget` (cola de desbloqueos de `game_provider`) usa
  `showDialog` con el contexto del `builder` de `MaterialApp.router`, que está encima del `Navigator`; si es así, esos
  diálogos fallarían igual que los avisos de la racha. No se tocó (código de la partida).
- `avatar_def.dart` conserva `unlockHint: 'Racha de 30 días'` en `legend_phoenix` (se vende en tienda; el texto no
  se muestra en ningún sitio). Es un resto, no una promesa visible.
- Historial de git: por estar el índice compartido con el trabajo de campaña, `daily_streak.dart` y los dos primeros
  tests (`daily_streak_test`, `daily_streak_config_test`) quedaron dentro del commit `38bbf48` («refactor(campaign)…»).
  El resto de commits de la racha se hizo con un índice privado para no repetirlo.

## Fase 5 — Tests y verificación continua
_(pendiente)_

## Fase 6 — Documentación y cierre
_(pendiente)_

## Qué no se pudo probar
_(se completa al final; hasta ahora nada se ejecutó en emulador ni dispositivo)_
