# Misión: estabilizar, limpiar, ordenar e implementar la economía del proyecto Sudoku

Eres Claude Code trabajando en un juego de Sudoku hecho con Flutter (`flutter_app/`) más un pipeline de generación de tableros en Python (`tools/`). Vas a dejar el proyecto sano, sin código muerto, ordenado por capas y con la economía nueva implementada y probada. Trabaja por fases, en el orden indicado, con commits pequeños.

## 0. Contexto que debes conocer

**Visión del juego.** Sudoku con dificultades (Easy, Intermediate, Hard, Expert, Evil, Mythic), un modo campaña/historia por mundos (estilo Wordscapes) y una gran variedad de consumibles y cosméticos. El dueño es un estudiante: prioriza código claro, defendible y fácil de mantener sobre soluciones ingeniosas.

**Estado verificado (auditoría previa, ya ejecutada):**

- Flutter, Riverpod (`flutter_riverpod`), `go_router`, `shared_preferences`. ~35.500 líneas en 164 archivos Dart, organizados por `features/<feature>/{domain,data,application,presentation}`.
- **No existe `flutter_app/test/` con tests de contenido previos**; ya hay tests nuevos en `flutter_app/test/economy/` y `flutter_app/test/progression/` (escritos, **nunca ejecutados**). Cada archivo tiene un grupo «funcionamiento actual» (debe pasar hoy) y otro «objetivo de diseño» (fallará hasta implementar la Fase 4).
- Herramientas de auditoría en `tools/economy/`: `audit_boards.py`, `audit_economy.py`, `economy_model.py`, `test_economy_model.py`. Solo usan la librería estándar de Python. `audit_economy.py` hoy da 10 OK y 21 FALLAN; los fallos son la lista de trabajo de la Fase 4.
- `docs/economy-audit.md` **es incorrecto** (cita 5 archivos inexistentes y dice que el proyecto usa Flame). No lo uses como fuente; se elimina en la Fase 6.
- Problemas de datos conocidos: `pubspec.yaml` no declara `assets/boards/campaign/stage_04/`; los mundos 5 al 10 de la campaña están definidos en código (niveles 326–875) pero **no tienen tableros**; hay 2 puzzles duplicados (`evil/evil_0912` = `mythic/mythic_0065`, `mythic/mythic_0241` = `mythic/mythic_0442`); hay un `assets/boards/mythic/.checkpoint.json` suelto.
- Las mecánicas de jefe (`BossType`: perfect, timeAttack, noHelp, fog, mixed) solo aplican multiplicador de recompensa; **no se aplican en la partida**.
- Archivos muy grandes: `lesson_catalog.dart` (1529 líneas), `campaign_level_complete_card.dart` (1400), `customization_screen.dart` (1364), `game_provider.dart` (1265), `roulette_modal.dart` (1207), `stats_screen.dart` (1164), `unlock_reward.dart` (1046, vive en `domain/` pero importa `material.dart` y widgets de presentación), `world_map_screen.dart` (1034).
- Duplicidades sospechosas de estructura: `features/hint` y `features/smart_hints`; `features/cosmetics` y `features/customization`; `app/theme` y `core/theme`; `features/unlock` con un solo servicio; `lib/shared` y `lib/ui/currency`.
- `board_repository_v2.dart` existe; `docs/runtime_dataset_integration_report.md` dice que `campaign_board_repository.dart` fue eliminado pero **el archivo sigue en el repo**. Verifica cuál se usa de verdad.
- El repositorio git está en la raíz `Sudoku/`. Hay cambios sin commitear (archivos `assets/boards/campaign/...` marcados como borrados en una ruta antigua, sin el prefijo `flutter_app/`) y `git status` es lento por la cantidad de archivos. Revísalo con cuidado antes de tocar nada.
- El dueño trabaja en Windows (`C:\Users\picos\...`). Los scripts de conveniencia deben tener versión PowerShell.

## 1. Reglas de trabajo (obligatorias)

1. **Crea una rama** `chore/limpieza-economia` desde el estado actual. Nunca trabajes sobre `main`/`master` directamente.
2. **Antes de escribir código, entra en modo plan** y presenta: (a) el inventario de la Fase 0, (b) la lista exacta de archivos que propones eliminar y mover, con la evidencia de cada uno, (c) las decisiones de la sección 8 que necesitas. Espera aprobación de esa lista antes de borrar nada.
3. **Cada fase termina con:** `flutter analyze` sin errores ni warnings nuevos, `flutter test` en verde y los scripts de `tools/economy/` ejecutados. Si algo falla, arréglalo antes de seguir. Commit por fase (o por grupo lógico dentro de la fase) con mensajes Conventional Commits (`fix:`, `refactor:`, `chore:`, `feat:`, `test:`, `docs:`).
4. **Las fases 2 y 3 no cambian comportamiento.** Solo eliminan y reordenan. Si al mover algo cambia una pantalla o un resultado, es un error tuyo.
5. **Mover archivos con `git mv`** para conservar el historial, y corregir los imports en el mismo commit.
6. **No borres por intuición.** Un archivo, clase o función se elimina solo si demuestras cero referencias (búsqueda de importaciones y de símbolo, y comprobación de que no se usa por clave JSON, nombre de asset o reflexión). Pon la evidencia en `docs/informe-limpieza.md`.
7. **No inventes cifras de economía.** Las únicas válidas son las de la sección 5. Si el código real contradice algo de este documento, avisa en lugar de improvisar.
8. **Compatibilidad con partidas guardadas.** Todo cambio en modelos persistidos (`Wallet`, progreso, campaña, racha) debe leer bien los datos ya guardados: valores por defecto para campos nuevos y conservar la lectura de claves antiguas (por ejemplo `souls` → `gems`).
9. **Idioma:** identificadores y comentarios de código en inglés; textos visibles para el jugador en español. No traduzcas identificadores existentes salvo que la fase lo pida.
10. **Cuando no puedas ejecutar algo** (por ejemplo un emulador), dilo explícitamente en el informe. Nunca declares que algo funciona sin haberlo ejecutado.

## 2. Fase 0 — Línea base (solo lectura)

1. `git status` (puede tardar) y explica qué son los archivos `assets/boards/...` marcados como borrados. Si son restos de una reestructuración antigua, propón restaurarlos o confirmar el borrado; no lo hagas sin aprobación.
2. `cd flutter_app && flutter pub get && flutter analyze && flutter test`. Registra el resultado exacto **antes** de cambiar nada (los tests del grupo «objetivo de diseño» deben fallar; los de «funcionamiento actual» deben pasar; si alguno de estos últimos falla, es un bug real o un error del test: investígalo y corrige lo que corresponda).
3. Ejecuta `python tools/economy/audit_boards.py` y `python tools/economy/audit_economy.py`. Guarda las salidas.
4. Crea `docs/informe-limpieza.md` con: línea base, y las secciones vacías de cada fase que irás llenando.

## 3. Fase 1 — Arreglos que bloquean

1. Declarar `assets/boards/campaign/stage_04/` en `pubspec.yaml`. Comprobar con un test que cada carpeta de `assets/boards/` existente esté declarada.
2. Reemplazar los 2 puzzles duplicados generando 2 nuevos con el generador de `tools/generator/` (misma dificultad, único por hash) y verificar unicidad con `audit_boards.py`. Eliminar `.checkpoint.json` de `assets/boards/mythic/` (mover el checkpoint a `tools/generator/` si el generador lo necesita).
3. **Mundos 5 al 10 sin tableros:** hoy definidos en `CampaignStage` y `_campaignStages` pero sin datos. Encontrar qué pasa al llegar al nivel 326 (probablemente una excepción al cargar el asset) y hacer que la interfaz muestre esos mundos como «Próximamente» y bloqueados, sin permitir entrar. No borres su definición: es contenido planificado.
4. Añadir un test que recorra todos los niveles de campaña con tablero disponible y compruebe que cargan (`BoardRepositoryV2.loadCampaignBoard`).

## 4. Fases 2 y 3 — Código muerto y orden (sin cambiar comportamiento)

### 4.1 Fase 2 — Detectar y eliminar lo que sobra

Método (deja el detalle en el informe):

- `flutter analyze` con las reglas de `unused_*`, y un script propio (Python o Dart) que liste cada `.dart` de `lib/` que **ningún otro archivo importa** y que no sea `main.dart`.
- Para cada clase, función y constante pública sin referencias, búsqueda con `grep`/`rg` incluyendo tests.
- Dependencias de `pubspec.yaml` sin uso en `lib/` (revisa especialmente `connectivity_plus`, `flutter_ntp`, `video_player`, `vibration`, `animations`, `confetti`, `google_fonts`, `audioplayers`). Elimina las que no se usen.
- Assets declarados en `pubspec.yaml` o presentes en `assets/` que ningún código referencia (audio, cosméticos). No borres imágenes referenciadas por ruta construida dinámicamente (por ejemplo `assets/cosmetics/backgrounds/${rarity}/...`): comprueba primero cómo se arman las rutas.
- Código comentado, `// TODO` ya resueltos, `print` de depuración, campos legados (`souls`, `coins` en el JSON de campaña) que ya nadie lee.
- Arquitectura «preparada para el futuro» que no se usa: `SudokuVariantType` (variantes Jigsaw, Hyper, Windoku, X), `WorldMusicProfile`, y cualquier otra marcada «NOT implemented». **Decisión pendiente (sección 8):** no las borres sin preguntar; propón mantener solo lo que el plan de producto necesite.
- `campaign_board_repository.dart` frente a `BoardRepositoryV2`: si el primero no se usa, eliminarlo; si se usa, unificar y dejar un solo repositorio de tableros (y renombrar `BoardRepositoryV2` → `BoardRepository`).
- Carpeta `tools/`: ordenar `tools/generator/` (hay decenas de `*_report.md`, `*_audit.json`, `generator_checkpoint_*.json`, `benchmark_*`). Mover los informes a `tools/generator/reports/` o eliminarlos si se regeneran solos; añadir a `.gitignore` los checkpoints. Verificar que los comandos del `README.md` raíz (por ejemplo `tools/generator/create_mock_boards.py`) existan; corregir el README si no.
- `exports/puzzles.json`: determinar si alguien lo usa; si no, eliminarlo o moverlo a `tools/`.
- `legacy_archive/` (LibGDX antiguo, ~miles de archivos de build): **no lo borres**; propón moverlo fuera del repo de trabajo o comprimirlo, y pide confirmación (ya está en `.gitignore`).

Mejorar en lugar de borrar cuando: dos implementaciones hacen lo mismo (quedarse con la mejor y migrar a ella), o el código sirve pero está duplicado (extraer una función o widget común).

### 4.2 Fase 3 — Orden de la arquitectura («fuera la sopa»)

Objetivo: estructura por funcionalidad con capas claras y sin dependencias al revés.

```
lib/
  app/            # arranque, router, tema de la app
  core/           # audio, tiempo, tema base, utilidades transversales
  shared/         # widgets y modelos reutilizables (incluye currency)
  features/<feature>/{domain,data,application,presentation}
```

Reglas de dependencia: `domain` no importa `flutter/material.dart`, `presentation` ni `application`; `presentation` puede usar `application` y `domain`; `data` implementa persistencia y no conoce widgets.

Trabajo concreto (comprueba cada punto en el código antes de actuar):

1. **`cosmetics/domain/unlock_reward.dart` (1046 líneas)** mezcla modelo de dominio con widgets y `ImageFilter`. Separar el modelo puro (`UnlockReward`) en `domain/` y los widgets de animación en `presentation/widgets/`.
2. **Unificar** `features/hint` + `features/smart_hints`; `features/cosmetics` + `features/customization`; `features/unlock` dentro de la feature a la que pertenece (probablemente `onboarding` o `progression`); `app/theme` + `core/theme` (dejar un solo lugar); `lib/ui/currency` → `shared/currency`. Justifica cada fusión en el informe y hazlas una por commit.
3. **Partir archivos grandes** con la regla: presentación ≤ 400 líneas, dominio/aplicación ≤ 300, salvo catálogos de datos. Prioridad: `game_provider.dart` (extraer la lógica de recompensas `_awardCoins` a un servicio de economía, además de pistas y autoguardado a colaboradores propios), `lesson_catalog.dart` (un archivo por categoría, o mover el contenido a JSON en `assets/`), `campaign_level_complete_card.dart`, `customization_screen.dart`, `roulette_modal.dart`, `stats_screen.dart`, `world_map_screen.dart`, `menu_screen.dart`, `victory_screen.dart`. Extraer sub-widgets a `widgets/` con nombres descriptivos.
4. **Un solo lugar para las cifras de economía:** hoy hay literales dispersos (`game_provider`, `campaign_provider`, `adventure_content`, `progression_provider`, `daily_mission`, `wheel_reward`, `roulette_modal`, `shop_catalog`, `xp_calculator`). Crear `features/economy/domain/economy_config.dart` con constantes con nombre y comentarios, y hacer que todo lo demás las lea de ahí. (En esta fase solo se centralizan los valores **actuales**; los valores nuevos se aplican en la Fase 4.)
5. **Nombres coherentes:** un solo patrón de nombres de archivos (`snake_case`), sufijos claros (`_screen`, `_provider`, `_storage`, `_service`), sin versiones en el nombre (`V2`).
6. Actualizar `docs/ARQUITECTURA.md` (créalo) con el árbol final y las reglas de dependencia.

## 5. Fase 4 — Implementar la economía definida

Fuente de verdad: esta sección y `tools/economy/economy_model.py`. Si `docs/diseno-economia.md` existe (el dueño puede exportar allí el documento de diseño), léelo también; ante una contradicción, avisa.

**Principios:** todo se gana jugando; gemas para cosméticos y consumibles premium, fichas (`tokens`) para consumibles y ruleta; la dificultad y el buen juego pagan más; una sola escala de rareza.

### 5.1 Ingresos

| Fuente | Gemas | Fichas |
| --- | --- | --- |
| Partida fácil / intermedia / difícil | 6–8 / 8–10 / 10–12 (sin cambio) | 2 / 3 / 4 |
| Partida experto / malvado / mítico | 12–15 / 15–18 / 20–25 (sin cambio) | 6 / 8 / 12 |
| Bonus sin errores ni pistas | +20 % gemas (sin cambio) | +1 ficha segura (hoy 25 % de azar); quitar el 10 % de ficha al azar |
| Reto diario | 8–10 (sin cambio) | +10 |
| Misión fácil / media / difícil / élite | 2–4 / 4–7 / 8–12 / 15–25 (sin cambio) | 5 / 8 / 12 / 20 |
| Subir de nivel | 10 (niveles 2–24), 15 (25–49), 20 (50+) | 10 (hasta 49), 15 (50+) |
| Campaña, nivel completado | sin cambio | valor actual × 3 |

Hitos de la racha **diaria** (hoy solo son texto en `streak_rewards.dart`; deben otorgarse de verdad, una sola vez por hito y persistidos):

| Días | Recompensa |
| --- | --- |
| 3 | 15 fichas |
| 7 | 30 fichas + 1 protector de racha + 5 % de gemas por partida |
| 14 | 50 fichas + 25 gemas + 10 % de XP |
| 30 | 100 fichas + 60 gemas + 1 giro de ruleta + 10 % de gemas |
| 60 | 200 fichas + 120 gemas + cofre con cosmético Raro o mejor |
| 100 | 300 fichas + 200 gemas + marco Legendario de racha |

La racha de victorias perfectas (`adventureProvider.streak`, hoy multiplica gemas ×1,05…×1,20) es **otra cosa**; conserva su lógica, nómbrala distinto en la interfaz y en el código, y aplica el bonus de la racha diaria con `streakProvider`.

### 5.2 XP por partida (`xp_calculator.dart`)

Eliminar los topes por dificultad y los bonus planos de filas/columnas/bloques. Extraer una función pura (por ejemplo `XpCalculator.fromStats(XpInput)`) para poder testearla sin construir `GameState`.

`XP = round(base × max(0.25, m))` con `m = 1 + 0.30 (sin errores ni pistas ni autocompletar) + 0.10 (terminar bajo el tiempo objetivo) o 0.20 (bajo el 80 %) + 0.05 (combo ≥ 10) o 0.10 (combo ≥ 20) − 0.10 por pista (máximo 0.30) − 0.15 si hubo errores − 0.35 si se autocompletó`.

Bases: easy 40, intermediate 65, hard 100, expert 150, evil 220, mythic 330. Resultados esperados (limpia / 1 error / 3 errores + 2 pistas): easy 56 / 38 / 30; intermediate 91 / 62 / 49; hard 140 / 95 / 75; expert 210 / 142 / 113; evil 308 / 209 / 165; mythic 462 / 314 / 248. Para `mult` de velocidad usa los `targetSeconds` actuales. La curva de nivel (`progression_curve.dart`) **no cambia**.

### 5.3 Consumibles (`shop_catalog.dart`, `wallet.dart`, storage)

Añadir `gemCost` (opcional) a `ShopConsumable`; un consumible se paga con fichas **o** con gemas. Ampliar `Wallet` con un campo por consumible nuevo, con lectura compatible de datos guardados.

| Consumible | Efecto | Precio | Tope | Estado |
| --- | --- | --- | --- | --- |
| Pista | Revela una celda | 8 fichas (x5: 32, x15: 90) | 30 | existe; sube precio y tope |
| Nota avanzada | Notas automáticas una partida | 3 fichas (x10: 24) | 15 | existe |
| Protector de racha | Cubre 1 día perdido | 60 fichas (x3: 150) | 3 | existe |
| Revisar errores | Marca las celdas mal puestas | 6 fichas | 10 | nuevo |
| Ojo de águila | Resalta una celda con jugada obvia | 4 fichas | 10 | nuevo |
| Escudo de error | Absorbe 1 error sin perder la partida perfecta ni un jefe «Perfecto» | 12 gemas | 5 | nuevo |
| Congelar tiempo | Detiene el reloj 60 s | 10 gemas | 5 | nuevo |
| Revivir | Continúa tras una derrota con 1 error menos | 25 gemas | 3 | nuevo |

Implementa **el efecto real en la partida** de cada consumible nuevo (no solo el inventario y la tienda), con tests. Si alguno exige una mecánica que aún no existe (por ejemplo «Congelar tiempo» necesita reloj/límite de tiempo; el «límite de errores» para «Revivir»), impleméntala mínima y avisa en el informe.

### 5.4 Rarezas (una sola enumeración compartida)

Crear una enumeración única `Rarity { common, rare, epic, legendary, mythic }` en un lugar compartido (por ejemplo `shared/rarity.dart`) con `label` en español y color, y hacer que avatares, marcos, fondos, marcos de tablero y premios la usen; eliminar `AvatarRarity`, `Rarity` (fondos) y adaptar `RewardRarity` de la ruleta (que es otra cosa: rareza del premio, puedes mantenerla si documentas por qué). Añadir `mythic` a los fondos (aún sin ninguno en el catálogo).

| Rareza | Color | Avatar (gemas) | Marco (gemas) |
| --- | --- | --- | --- |
| Común | `#9E9E9E` | 100–150 | 150–200 |
| Raro | `#2196F3` | 250–400 | 400–500 |
| Épico | `#9C27B0` | 600–900 | 1.000–1.200 |
| Legendario | `#FFB300` | 1.200–1.800 | 2.000–2.300 |
| Mítico | `#E53935` | 2.500–3.000 | 3.500–4.000 |

Los precios de avatares **no cambian**. Precios de marcos actuales → nuevos: `frame_metallic` 450→150, `frame_minimal` 500→200, `frame_energy` 700→400, `frame_crystal` 900→500, `frame_neon` 1200→1000, `frame_cosmic` 1600→1200, `frame_dragon` 2000→2000, `frame_phoenix` 2200→2300, `frame_void` 3000→3500, `frame_aether` 3500→4000. El catálogo completo de avatares + marcos debe sumar 31.900 gemas.

Origen de cosméticos fuera de la tienda (aplicar en los cofres de campaña, `WorldChest.generateReward` y equivalentes):

| Origen | Rareza | Probabilidad de cosmético |
| --- | --- | --- |
| Cofre de mundo | Común 70 %, Raro 25 %, Épico 5 % | 15 % |
| Cofre de jefe | Raro 55 %, Épico 35 %, Legendario 10 % | 35 % (como hoy) |
| Cofre de mundo completado | Épico 55 %, Legendario 40 %, Mítico 5 % | 100 % |

Reglas: tras 10 tiradas de cofre con cosmético sin salir Épico o mejor, la siguiente es un Épico garantizado (persistir el contador). Si el jugador ya tiene el cosmético, recibe el 35 % de su precio en gemas. Los cofres usan hoy un generador con semilla determinista (`_SimpleRng(level * 7 + stage * 13)`): mantén la determinación por nivel para que abrir el mismo cofre dé el mismo resultado, y aplica el contador de garantía sobre el resultado.

### 5.5 Recompensas de nivel (`level_rewards.dart`, `background_catalog.dart`)

Hoy hay solo 11 hitos y ninguno pasa del nivel 50; subir de nivel da 5–10 gemas aleatorias y ninguna ficha. Nuevo:

| Nivel | Cosmético | Objetos |
| --- | --- | --- |
| 5 | Avatar Común | 5 pistas |
| 10 | Avatar Raro | 1 protector de racha |
| 15 | Marco Raro | 5 notas avanzadas |
| 20 | Avatar Épico | 10 pistas |
| 25 | Fondo Épico | 2 escudos de error |
| 30 | Marco Épico | 3 giros de ruleta |
| 40 | Fondo Legendario | 15 pistas |
| 50 | Avatar Legendario | 2 «revivir» |
| 60 | Marco Legendario | 3 escudos de error |
| 75 | Fondo Legendario | 5 giros de ruleta |
| 100 | Avatar y Fondo Míticos | 5 «revivir» |

Los fondos se desbloquean por nivel (no se venden): Raros en los niveles 4 y 8, Épicos en 12, 18 y 25, Legendarios en 35, 50, 65 y 80. Ajustar `unlockLevel` en `background_catalog.dart` (hoy van de 2 a 30). Los tests deben poder comprobar que hay un hito al menos cada 10 niveles hasta el 100 y que existe recompensa en el nivel 100. Si faltan assets para algún cosmético de hito (por ejemplo un avatar Mítico), usa el existente de esa rareza y deja constancia del hueco en el informe; **no generes imágenes**.

### 5.6 Ruleta (`wheel_reward.dart`, `roulette_modal.dart`, `wheel_provider.dart`)

Precios de giro: 15 fichas por 1 giro, 50 por 4, 110 por 10 (hoy 5 / 15 / 30). Premios (peso): fichas 5 (14), 10 (12), 20 (8), 40 (3), 75 (2); gemas 2 (14), 5 (12), 10 (8), 15 (4); pistas 1 (12), 2 (7), 3 (3); notas avanzadas 1 (5), 2 (2); x2 (3); giro gratis (4); «Intentar de nuevo» (8). Peso total 121; «Intentar de nuevo» ≈ 6,6 %; valor esperado ≈ 5,1 fichas + 1,9 gemas por giro (retorno ≈ 59 % del costo). Conservar el giro gratuito diario.

### 5.7 Misiones diarias

`DailyMission` recibe `tokensReward` (fácil 5, media 8, difícil 12, élite 20) y se otorga junto con las gemas. Las gemas de misiones no cambian. Persistencia y lectura compatible con misiones ya guardadas del día.

### 5.8 Cierre de la fase

1. `flutter test` en verde, **incluido** el grupo «objetivo de diseño» de cada test existente (si un test contradice esta sección, corrige el test y explica por qué en el informe).
2. `python tools/economy/audit_economy.py` con **0 FALLA** (excepto el ítem «Los jefes aplican su mecánica» si aún no se hizo, que pertenece a la fase de campaña; si es así, déjalo documentado).
3. `python tools/economy/economy_model.py` produce los mismos números que el juego: renta diaria del jugador regular ≈ 97 gemas, 67 fichas, 566 XP; catálogo completo ≈ 413 días.
4. Añadir tests nuevos: XP (los 18 valores de arriba), recompensas por partida, racha diaria (una vez por hito), subir de nivel (recompensa de gemas y fichas, varios niveles de golpe), compra de cada consumible (gemas o fichas, tope, saldo insuficiente), duplicados de cosméticos, cofres con garantía, ruleta (pesos, suma, valor esperado por muestreo con semilla fija).

## 6. Fase 5 — Tests y verificación continua

1. Estructura de `flutter_app/test/` espejo de `lib/features/`.
2. Tests de proveedores con `ProviderContainer` y `SharedPreferences.setMockInitialValues`.
3. Test que parsea **todos** los JSON de `assets/boards/` y valida que la solución es un sudoku válido y que el puzzle es coherente con ella (mismo criterio que `audit_boards.py`), o al menos una muestra representativa por dificultad si tarda demasiado.
4. Crear `tools/check_all.ps1` (Windows) y `tools/check_all.sh` que ejecuten en orden: `flutter analyze`, `flutter test`, `python tools/economy/audit_boards.py`, `python tools/economy/audit_economy.py`, `python -m unittest tools/economy/test_economy_model.py`. Debe fallar (código de salida ≠ 0) si algo falla.
5. Opcional: workflow de GitHub Actions que corra lo mismo.

## 7. Fase 6 — Documentación y cierre

1. **Eliminar** `docs/economy-audit.md` (es incorrecto) y actualizar `docs/runtime_dataset_integration_report.md` o marcarlo como histórico.
2. `README.md`: comandos reales, estructura real y cómo ejecutar `tools/check_all.ps1`.
3. `docs/ARQUITECTURA.md` (capas y reglas) y `docs/informe-limpieza.md` (qué se eliminó, qué se movió, evidencia, qué se decidió no tocar y por qué).
4. `CHANGELOG.md` con la versión de este trabajo.
5. Resumen final para el dueño: qué cambió, qué se probó y **qué no se pudo probar**, y la lista corta de pendientes.

## 8. Decisiones que debes pedir al dueño (no las asumas)

1. ¿Se elimina o se archiva fuera del repo `legacy_archive/`?
2. ¿Se conservan las variantes de Sudoku (Jigsaw, Hyper, Windoku, X) y el `WorldMusicProfile` como planificados, o se eliminan hasta que existan?
3. Los archivos marcados como borrados en `assets/boards/...`: ¿restaurar o confirmar el borrado?
4. Los textos del juego usan voseo rioplatense («Colocá», «Tenés», «Demostrame»). El dueño está en Colombia: ¿unificar a español neutro con tuteo («Coloca», «Tienes», «Demuéstrame»)? Es un cambio de textos visibles, hazlo solo con aprobación y en un commit propio.
5. ¿Cuántas misiones diarias reparte realmente el juego? La economía asume 3 (fácil, media, difícil). Si son otras, avisa y recalcula con `economy_model.py`.

## 9. Lo que NO debes hacer

- No borres assets, tableros ni carpetas sin evidencia y aprobación.
- No cambies la curva de nivel ni los precios de avatares.
- No añadas dependencias nuevas salvo que sea imprescindible (y justifícalo).
- No mezcles refactor y cambio de comportamiento en el mismo commit.
- No dejes tests desactivados (`skip`) ni comprobaciones «siempre verdaderas» para que algo pase.
- No afirmes que algo funciona si no lo ejecutaste.

## 10. Entrega

Termina con: rama y commits, resultado de `tools/check_all`, el informe `docs/informe-limpieza.md` y un mensaje corto con lo que sigue (campaña: mecánicas de jefe y tableros de los mundos 5 al 10; historia; más consumibles).
