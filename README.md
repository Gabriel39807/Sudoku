# 🍬 Sugardoku

**Un Sudoku que enseña a jugar.** Juego móvil hecho en Flutter, con tableros clasificados según las técnicas humanas necesarias para resolverlos, campaña, academia, economía interna y tres idiomas.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3-5B4DB1)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Blender](https://img.shields.io/badge/Blender-E87D0D?logo=blender&logoColor=white)

> Autor: **Gabriel Santiago Pico Santos** · [@Gabriel39807](https://github.com/Gabriel39807)
> Estado: en desarrollo, preparando su publicación en Google Play.

<p align="center">
  <img src="docs/capturas/menu.png" width="19%" alt="Menú principal">
  <img src="docs/capturas/dificultad.png" width="19%" alt="Selección de dificultad">
  <img src="docs/capturas/partida.png" width="19%" alt="Partida">
  <img src="docs/capturas/academia.png" width="19%" alt="Academia de técnicas">
  <img src="docs/capturas/estilo.png" width="19%" alt="Personalización">
</p>

## Qué tiene

- **5.500 tableros** en seis dificultades, además de los de campaña.
- **Academia** con 65 técnicas, desde *Naked Single* en adelante, con demostración y práctica.
- **Campaña** por mundos, con tableros de distintos tamaños y jefes (los primeros 4 mundos son jugables).
- **Desafío diario**, rachas, misiones, logros, cofres y ruleta.
- **Personalización**: avatares, marcos, fondos y temas.
- **Español, inglés y portugués**.
- Notificaciones locales y documentos legales dentro de la app.

## El problema interesante: medir la dificultad

Contar casillas vacías no dice qué tan difícil es un Sudoku. Lo que importa es **qué razonamiento exige**. Por eso el proyecto incluye en Python un *solver* que resuelve como una persona, y un generador que clasifica cada tablero por las técnicas que necesita.

| Dificultad | Técnicas requeridas |
|---|---|
| Easy | Naked / Hidden Singles |
| Intermediate | Naked / Hidden Pairs y Triples |
| Hard | Pointing Pairs, Box-Line Reduction |
| Expert | X-Wing, Swordfish |
| Evil | XY-Wing, Forcing Chains |
| Mythic | Forcing Chains, Nishio |

## Arquitectura

La app está organizada **por funcionalidad** (`game`, `campaign`, `economy`, `learning`…), y cada una separa sus capas según lo que necesita:

```
flutter_app/lib/
├── features/<funcionalidad>/
│   ├── domain/         reglas y modelos
│   ├── application/    estado y casos de uso (Riverpod)
│   ├── data/           persistencia
│   └── presentation/   pantallas y widgets
├── shared/             componentes reutilizables
└── core/               tema y audio
tools/                  generador, solver humano y auditorías (Python)
```

| Área | Herramientas |
|---|---|
| App | Flutter, Dart, Riverpod, go_router, gen-l10n |
| Persistencia | shared_preferences (funciona sin servidor) |
| Datos | Python: generación, solver y auditoría de tableros y economía |
| Arte | Blender con scripts en Python (mascota, cofres, mundos, escenarios) |

## Calidad

- **Más de 1.200 tests** automatizados (unitarios y de widgets).
- Tests de integridad: cada premio anunciado tiene que existir y quedar guardado.
- Auditorías que validan los tableros y comprueban el balance de la economía leyendo el código real.

## Historia

El proyecto empezó en mayo de 2026 como un juego en **Java con LibGDX** y se migró a **Flutter**.

## Ejecutar

```bash
cd flutter_app
flutter pub get
flutter run
```

```bash
flutter analyze
flutter test
```

Generación y auditoría de tableros: [guía de desarrollo](docs/DESARROLLO.md).
