# Agregar contenido

## La regla de oro

Lo que un jugador ya tiene no se mueve: **no se renombran IDs, no se borran
piezas y todo lo nuevo va AL FINAL** de su lista. Las paletas se guardan por
posición, así que insertar una en el medio le cambia la paleta al jugador.

## Una colección nueva (25 piezas)

```powershell
python tool/add_collection.py sandia "de Sandía" FF5470 123A1C B8F2A0
```

```powershell
flutter test tool/bake_backgrounds_test.dart
```

```powershell
python tool/pack_backgrounds.py
```

Argumentos: id (minúsculas, sin tildes), frase del nombre, color principal,
color oscuro y color de acento. Copia las filas de una colección existente con
los nombres y colores nuevos. Precios y reglas de desbloqueo salen solos.

Después de hornear, revisar con `git status` que solo cambien los fondos
esperados y restaurar los archivos de plataforma si Flutter los tocó.

## Piezas sueltas

Agregar la fila al final del catálogo que corresponda (avatares, marcos,
fondos, cielos). Si es un fondo, hornearlo como arriba.

## Cerrar el cambio

```powershell
$env:UPDATE_CONTENT=1; flutter test test/economy/content_growth_test.dart; Remove-Item Env:UPDATE_CONTENT
```

Eso anota las piezas nuevas. **Mirá el diff de `test/fixtures/content_rules.tsv`:
solo tiene que haber líneas agregadas.** Una línea cambiada o borrada significa
que le estás tocando algo a un jugador. Después, `flutter test` completo.

## Topes conocidos

- Las paletas comunes no pueden pasar de 100 (desde ahí van las especiales).
  El test `content_growth_test.dart` avisa.
- Los premios por nivel llegan hasta el 99.

## Pantallas nuevas

Sumar la ruta en `test/screens_layout_test.dart` para que se revise en tablet y
teléfono.
