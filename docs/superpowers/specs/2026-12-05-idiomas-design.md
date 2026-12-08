# Idiomas y países — diseño

## Intención
Que Sugardoku llegue a más público (español, inglés, portugués de Brasil) sin que cada
texto nuevo, cada cosmético o cada país nuevo vuelva a costar un esfuerzo manual ni
rompa en silencio. El dueño pidió "el trabajo más completo y que no dé dolores de
cabeza a futuro": se elige el enfoque oficial de Flutter (`gen-l10n`, ARB) migrando todo.

## Metas
- Interfaz completa en es / en / pt-BR, con el idioma del teléfono por defecto y un
  selector en Ajustes (Automático, Español, English, Português).
- Textos legales por idioma, con las reglas de cada región donde se publique.
- Una red de seguridad automática: nadie puede agregar un texto sin traducir.

## No metas
- Idiomas de derecha a izquierda (árabe, hebreo): otro proyecto.
- Traducción profesional: las traducciones las escribe Claude; se recomienda revisión nativa
  antes de publicar (sobre todo inglés y portugués legales).
- Compras con dinero real o anuncios: siguen apagados; sus textos ya existen.

## Enfoques considerados
1. **Todo en ARB (gen-l10n)** — elegido. Estándar, tipado, plurales ICU, herramientas.
2. Por etapas — descartado por el dueño: deja la app mezclada.
3. Diccionario propio — descartado: frágil.

## Decisiones de diseño
- `lib/l10n/app_es.arb` es la plantilla; `app_en.arb`, `app_pt.arb` (portugués de Brasil).
  El código generado se commitea para que los tests no dependan de generarlo.
- `context.l10n`: extensión que usa el delegado y, si no hay (tests con `MaterialApp`
  pelado), cae al español. Así los ~1000 tests existentes no cambian.
- Código sin `BuildContext` (avisos, storage): `lookupAppLocalizations(locale)` con el
  idioma elegido, guardado en un `localeProvider`.
- Catálogos (≈600 cosméticos, lecciones, logros, tienda): el dominio conserva el texto
  en español como original; la pantalla traduce por `id` con mapas por idioma en
  `lib/l10n/catalog/`. Un test exige que cada id del catálogo exista en cada idioma.
- Idioma por defecto si el del teléfono no está soportado: inglés.
- Plurales y números con ICU/`intl`, nunca con `== 1 ? :`.
- Legales: un documento por idioma (`legal_documents_<idioma>.dart`) y una sección de
  derechos por región, verificada contra la norma. Copias web en `docs/legal/<idioma>/`.

## Red de seguridad (lo que evita los dolores de cabeza)
1. Test de completitud: mismas claves y mismos parámetros en todos los idiomas.
2. Test de textos fijos: ningún `Text('…')`, `label:`, `title:`… con texto literal en
   `lib/` (con lista de excepciones explícita y comentada).
3. Test de catálogos: todo id tiene nombre en cada idioma.
4. Test de pantallas en cada idioma con textos largos (alemán simulado no; inglés/portugués
   suelen ocupar +30 %): sin desbordes.

## Lo que queda al constructor
Orden de migración por feature, nombres de claves, vocabulario de los catálogos.
