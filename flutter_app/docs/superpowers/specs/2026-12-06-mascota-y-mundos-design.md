# Mascota y mundos — diseño

## Intención
Sugardoku se ve plano frente a juegos como CodyCross. Dos causas: no hay un personaje con quien conectar, y los mundos son tarjetas en una lista, no lugares. Queremos una mascota con presencia y mundos que se sientan paisajes, sin quitar ninguna función.

## Metas
- Una mascota, un **gatito de caramelo**, presente en los momentos clave y que reacciona al juego.
- Mundos como un **mapa ilustrado con camino** por el que se avanza.
- Más adicción: la mascota celebra, consuela y recuerda.

## No metas
- No cambia la economía, las reglas ni la campaña.
- No reemplaza los avatares de colección (siguen siendo cosméticos del jugador).
- No hay compras ni anuncios nuevos.

## Anti-metas
- Que pese o vaya lenta: nada de animaciones que bajen de 60 fps en la tablet.
- Que se vea pegada: una mascota con otro estilo que el resto de la interfaz.

## Enfoque elegido (decidido con el dueño)
**Opción C:** mascota **dibujada en código** (`CustomPainter` con piezas y expresiones animadas, para que reaccione); paisajes del mapa **ilustrados** (imágenes generadas, con licencia revisada antes de publicar).

Alternativas descartadas: todo en código (mundos demasiado simples) y todo ilustrado (la mascota no podría reaccionar con soltura).

## Entrega en dos proyectos, en este orden
1. **Mascota** (reutilizable en toda la app).
2. **Mapa de mundos** (usa la mascota como marcador de avance).

### Proyecto 1: la mascota
- Un widget `CandyKitty` con estados: reposo (parpadea y respira), contenta, triste, animando, durmiendo.
- Se pinta con la paleta activa de la app, así hereda los temas.
- Aparece en: menú principal, pantalla de victoria, derrota, tablero (reacción discreta a aciertos y errores) y pantalla de carga.
- El nombre es decisión del dueño (propuesta: **Gomi**).
- Pruebas: un test de render por estado y expresión, otro que verifica que no desborda en pantallas chicas y apaisadas, y otro de rendimiento (sin repintados innecesarios).

### Proyecto 2: el mapa
Se diseña aparte cuando la mascota esté lista.

## Queda a criterio de quien construya
Las proporciones exactas del gatito, la paleta de caramelo y el ritmo de las animaciones, siempre dentro del estilo actual de la interfaz.
