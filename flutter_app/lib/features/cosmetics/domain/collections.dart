import '../../economy/domain/look_unlocks.dart';
import 'collection_themes.dart';

export 'collection_themes.dart';

typedef CollectionPiece = ({LookKind kind, String id});

/// A themed set: pieces for every section in the same colours.
class Collection {
  final CollectionTheme theme;

  const Collection(this.theme);

  String get name => 'Colección ${theme.phrase}';

  List<CollectionPiece> get pieces => [
        for (var i = 0; i < 10; i++) (kind: LookKind.avatar, id: 'col_a_${theme.id}_$i'),
        for (var i = 0; i < 5; i++) (kind: LookKind.avatarFrame, id: 'col_f_${theme.id}_$i'),
        for (var i = 0; i < 5; i++) (kind: LookKind.boardFrame, id: 'col_b_${theme.id}_$i'),
        for (var i = 0; i < 3; i++) (kind: LookKind.background, id: 'col_g_${theme.id}_$i'),
        (kind: LookKind.sky, id: 'col_s_${theme.id}'),
        (kind: LookKind.palette, id: '${Collections.firstPalette + collectionThemes.indexOf(theme)}'),
      ];
}

class Collections {
  Collections._();

  static final List<Collection> all = [for (final theme in collectionThemes) Collection(theme)];

  /// Index of the first collection palette: they are the last ones of the list.
  static final int firstPalette = LookUnlocks.ids(LookKind.palette).length - collectionThemes.length;

  static bool isCollectionPiece(LookKind kind, String id) =>
      kind == LookKind.palette ? int.parse(id) >= firstPalette : id.startsWith('col_');
}

/// The wardrobe stays short: collections are browsed in the shop and only show
/// up there once won.
bool inWardrobe(String id, {required bool owned}) => owned || !id.startsWith('col_');
