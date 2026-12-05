"""Adds a themed collection (25 pieces) at the end of every section.

    python tool/add_collection.py sandia "de Sandía" FF5470 123A1C B8F2A0
    flutter test tool/bake_backgrounds_test.dart
    python tool/pack_backgrounds.py

Arguments: id, phrase, main colour, deep colour, accent colour. The rows of an
existing collection are copied with the new name and colours. Always appended:
palettes are saved by position, so nothing already shipped may move.
"""
import pathlib
import re
import sys

DOMAIN = pathlib.Path('lib/features/cosmetics/domain')
THEMES = DOMAIN / 'collection_themes.dart'
SKIES = pathlib.Path('lib/features/customization/domain/game_background_theme.dart')
DATA = ['collection_avatars', 'collection_avatar_frames', 'collection_board_frames', 'collection_backgrounds']
THEME = re.compile(r"CollectionTheme\('(\w+)', '([^']+)', Color\(0xFF(\w{6})\), Color\(0xFF(\w{6})\), Color\(0xFF(\w{6})\)\)")


def read(path):
    text = path.read_bytes().decode()
    return text.replace('\r\n', '\n'), '\r\n' in text


def write(path, text, crlf):
    path.write_bytes((text.replace('\n', '\r\n') if crlf else text).encode())


def scale(colour, factor):
    return ''.join(f'{int(int(colour[i:i + 2], 16) * factor):02X}' for i in (0, 2, 4))


def shades(main, dark, accent):
    return [main, dark, accent, scale(main, 0.5), scale(dark, 0.75)]


def main(new_id, phrase, *colours):
    colours = [c.upper() for c in colours]
    assert re.fullmatch('[a-z]+', new_id), 'id: lowercase letters only'
    assert len(colours) == 3 and all(re.fullmatch('[0-9A-F]{6}', c) for c in colours), 'three RRGGBB colours'
    themes_text, themes_crlf = read(THEMES)
    themes = THEME.findall(themes_text)
    assert new_id not in [t[0] for t in themes], f'{new_id} already exists'
    assert phrase not in [t[1] for t in themes], f'phrase "{phrase}" already used'
    number = len(themes)
    template_id, template_phrase, *template_colours = themes[number % 24]
    swap = dict(zip(shades(*template_colours), shades(*colours)))

    def recolour(match):
        assert match[1] in swap, f'colour {match[1]} of the template has no replacement'
        return f'Color(0xFF{swap[match[1]]})'

    pending = []
    for name in DATA:
        path = DOMAIN / f'{name}.dart'
        text, crlf = read(path)
        rows = [line for line in text.split('\n') if re.search(rf"'col_[afbg]_{template_id}_\d+'", line)]
        assert rows, f'no rows for {template_id} in {name}'
        copies = []
        for index, row in enumerate(rows):
            row = row.replace(f'_{template_id}_', f'_{new_id}_').replace(template_phrase, phrase)
            row = re.sub(r'Color\(0xFF(\w{6})\)', recolour, row)
            if name == 'collection_backgrounds':
                level = min(99, (8, 30, 52)[index] + 2 * number)
                row = re.sub(r'level: \d+', f'level: {level}', row)
            copies.append(row)
        end = text.rindex('\n];')
        pending.append((path, text[:end] + '\n' + '\n'.join(copies) + text[end:], crlf))

    end = themes_text.rindex('\n];')
    line = (f"\n  CollectionTheme('{new_id}', '{phrase}', Color(0xFF{colours[0]}), "
            f"Color(0xFF{colours[1]}), Color(0xFF{colours[2]})),")
    pending.append((THEMES, themes_text[:end] + line + themes_text[end:], themes_crlf))

    skies, skies_crlf = read(SKIES)
    # The last value of the enum is the one closed with a semicolon.
    last = skies.index('\n  );\n\n  final String id;')
    sky = (f"\n  col{new_id.capitalize()}(\n    id: 'col_s_{new_id}',\n    label: 'Cielo {phrase}',\n"
           f"    gradientColors: [Color(0xFF{colours[1]}), Color(0xFF{colours[0]})],")
    pending.append((SKIES, skies[:last] + '\n  ),' + sky + skies[last:], skies_crlf))

    # Nothing is written until every file could be prepared.
    for path, text, crlf in pending:
        write(path, text, crlf)
    print(f'Added "{phrase}". Now bake and pack the backgrounds, then run the tests (see docs).')


if __name__ == '__main__':
    if len(sys.argv) != 6:
        sys.exit(__doc__)
    main(*sys.argv[1:])
