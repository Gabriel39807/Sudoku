# Gomi, la mascota — plan de implementación

> Para quien ejecute: usar superpowers:executing-plans. Los pasos usan casillas.

**Meta:** un gatito de caramelo dibujado en código, con estados animados, presente en los momentos clave de la app.

**Arquitectura:** un widget `CandyKitty` (`StatefulWidget`) con un `AnimationController` que gobierna parpadeo, respiración y rebote; lo pinta un `CustomPainter` puro a partir de `KittyMood` y de valores de animación. Cada pantalla solo pone el widget con el estado que toca.

**Tecnología:** Flutter 3.44, `CustomPainter`, Riverpod (solo para leer eventos de partida en la fase 3).

**Spec:** `docs/superpowers/specs/2026-12-06-mascota-y-mundos-design.md`

## Restricciones globales
- Nombre de la mascota: **Gomi**. Aspecto: gato redondo tipo gominola rosa brillante, orejas de corazón de caramelo, cola de bastón de caramelo en espiral, mejillas, ojos con brillo.
- Sin recursos binarios nuevos: todo en código.
- Texto visible solo vía `context.l10n` (hay una guarda que lo exige).
- Una sola animación por instancia; debe parar cuando el widget se desmonta o `TickerMode` lo apaga.
- No se toca economía, reglas ni campaña.

## Foco de revisión
- Tamaño muy chico (40 px) y muy grande (400 px): no desborda ni se deforma.
- Cambio de estado a mitad de animación: no salta ni lanza error.
- Pantalla apaisada con poca altura: el gatito se reduce, no desborda.
- Widget desmontado con la animación en curso: sin excepción al terminar el test.
- Accesibilidad: lleva etiqueta semántica traducida.

---

### Tarea 1: el widget y su pintor
**Archivos:** crear `lib/shared/widgets/candy_kitty.dart`; test `test/shared/candy_kitty_test.dart`.
**Produce:** `enum KittyMood { idle, happy, sad, cheer, sleepy }` y `class CandyKitty extends StatefulWidget { const CandyKitty({super.key, this.mood = KittyMood.idle, this.size = 160}); }`.
- [ ] Tests: renderiza cada `KittyMood` sin excepción a 40, 160 y 400 px; cambiar `mood` en caliente no lanza; al desmontar no queda ningún `Ticker` activo; expone `Semantics` con la etiqueta `context.l10n.kittyEtiqueta`.
- [ ] Ver fallar, implementar (cuerpo, orejas, cola, ojos, boca por estado; parpadeo cada ~4 s; respiración continua; rebote en `happy`/`cheer`), ver pasar.

### Tarea 2: textos
**Archivos:** `lib/l10n/app_es.arb`, `app_en.arb`, `app_pt.arb`, regenerar con `flutter gen-l10n`.
- [ ] Claves `kittyEtiqueta` ("Gomi, tu gatito de caramelo") y frases cortas de reacción: `kittyAnimo`, `kittyConsuelo`, `kittyFelicitacion`. Pasan los tests de completitud ARB.

### Tarea 3: integración en pantallas
**Archivos:** `menu_screen.dart`, pantalla de victoria, pantalla de derrota, `startup_gate.dart`, panel lateral del tablero.
- [ ] Menú: Gomi en reposo junto al título, sin tapar atajos (probar 1138×711, 711×1138, 360×740, 740×360).
- [ ] Victoria: `cheer`. Derrota: `sad`. Carga: `sleepy`/`idle`.
- [ ] Tablero: reacciona `happy` al acierto y `sad` al error durante ~1,2 s y vuelve a `idle`; no cubre el tablero ni los botones.
- [ ] Tests de las pantallas existentes siguen pasando; test nuevo por pantalla que verifica que `CandyKitty` está presente con el estado esperado.

### Tarea 4: verificación
- [ ] `flutter analyze` sin errores, suite completa en verde, y revisión visual en la tablet (con tu permiso para instalar).
