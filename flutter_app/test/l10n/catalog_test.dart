import 'dart:io';
import 'dart:ui' show Locale;
import 'package:flutter_app/core/theme/theme_palette.dart';
import 'package:flutter_app/features/campaign/domain/adventure_content.dart';
import 'package:flutter_app/features/campaign/domain/campaign_level.dart';
import 'package:flutter_app/features/challenge/domain/streak_tier.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_def.dart';
import 'package:flutter_app/features/cosmetics/domain/avatar_frame_def.dart';
import 'package:flutter_app/features/cosmetics/domain/background_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_frame_catalog.dart';
import 'package:flutter_app/features/cosmetics/domain/board_theme.dart';
import 'package:flutter_app/features/cosmetics/domain/collection_themes.dart';
import 'package:flutter_app/features/customization/domain/game_background_theme.dart';
import 'package:flutter_app/features/economy/domain/consumable_type.dart';
import 'package:flutter_app/features/economy/domain/shop_catalog.dart';
import 'package:flutter_app/features/learning/data/lesson_catalog.dart';
import 'package:flutter_app/features/legal/domain/legal_documents.dart';
import 'package:flutter_app/features/legal/domain/legal_info.dart';
import 'package:flutter_app/features/legal/domain/prize_odds.dart';
import 'package:flutter_app/features/progression/domain/achievement.dart';
import 'package:flutter_app/l10n/catalog/catalog.dart';
import 'package:flutter_app/l10n/catalog/catalog_en.dart';
import 'package:flutter_app/l10n/catalog/catalog_pt.dart';
import 'package:flutter_app/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';


/// Every text that the data tables hand to the screens, read through its
/// getter. Reading them in Spanish gives the source texts; reading them again
/// in another language must change every one of them, unless the dictionary
/// says on purpose that the word is the same (a name like "Swordfish").
List<String Function()> _readers() {
  final readers = <String Function()>[];
  void add(Iterable<Object> items, List<String Function(dynamic)> fields) {
    for (final item in items) {
      for (final field in fields) {
        readers.add(() => field(item));
      }
    }
  }

  add(AvatarCatalog.all, [(a) => (a as AvatarDef).name, (a) => (a as AvatarDef).description]);
  add(AvatarFrameCatalog.all, [(f) => (f as AvatarFrameDef).name]);
  add(GemFrameStyle.all, [(f) => (f as GemFrameStyle).name]);
  add(BackgroundCatalog.all, [(b) => (b as dynamic).name as String]);
  add(BoardTheme.defaults, [(b) => (b as BoardTheme).name]);
  add(AppPalette.all, [(p) => (p as AppPalette).label]);
  add(GameBackgroundTheme.values, [(t) => (t as GameBackgroundTheme).label]);
  add(collectionThemes, [(t) => (t as CollectionTheme).phrase]);
  add(ShopCatalog.consumables, [(c) => (c as ShopConsumable).name, (c) => (c as ShopConsumable).description]);
  add(AchievementRegistry.all(), [(a) => (a as Achievement).title, (a) => (a as Achievement).description]);
  add(CampaignStage.values, [
    (s) => (s as CampaignStage).name,
    (s) => (s as CampaignStage).subtitle,
    (s) => (s as CampaignStage).description,
  ]);
  add(BossType.values, [(b) => (b as BossType).label, (b) => (b as BossType).description]);
  add(CodexEntry.registry, [(e) => (e as CodexEntry).name, (e) => (e as CodexEntry).description]);
  add(ConsumableType.values, [(c) => (c as ConsumableType).label, (c) => (c as ConsumableType).pluralLabel]);
  add(StreakTier.values, [(t) => (t as StreakTier).label, (t) => (t as StreakTier).description]);
  // The lessons: the written ones and the ones built from real positions.
  for (final t in LessonTechniqueRegistry.all()) {
    readers.addAll([
      () => t.name,
      () => t.description,
      () => t.whatItSolves,
      () => t.whenToUse,
      () => t.explanation,
      for (final c in t.conceptCards) ...[() => c.title, () => c.description],
      // Read again each time: the built lessons are written in the language of the moment.
      for (var i = 0; i < t.demonstration.length; i++) ...[
        () => t.demonstration[i].title,
        () => t.demonstration[i].description,
      ],
      for (var i = 0; i < t.exercises.length; i++) ...[
        () => t.exercises[i].question,
        () => t.exercises[i].feedbackCorrect,
        () => t.exercises[i].feedbackIncorrect,
      ],
    ]);
  }
  // The legal texts, read again each time like the lessons.
  final documents = <LegalDocument Function()>[() => privacyPolicy, () => termsOfUse, () => purchasesPolicy, () => adsPolicy];
  for (final document in documents) {
    readers.add(() => document().title);
    for (var i = 0; i < document().sections.length; i++) {
      readers.addAll([() => document().sections[i].title, () => document().sections[i].body]);
    }
  }
  readers.add(() => LegalInfo.effectiveText);
  for (var i = 0; i < chestOdds().length; i++) {
    readers.add(() => chestOdds()[i].chest);
  }
  return readers;
}

List<String> _read(List<String Function()> readers, String code) {
  currentL10n = lookupAppLocalizations(Locale(code));
  return [for (final r in readers) r()];
}

/// "Pizza de Uva" reads the same in Portuguese as in Spanish when both halves are
/// known: it is built from a translated head and a translated ending.
bool _isFamilyMember(String source, Map<String, String> dictionary) => catalogTails.any(
      (tail) => source.endsWith(' $tail') && dictionary.containsKey(source.substring(0, source.length - tail.length - 1)),
    );

void main() {
  tearDown(() => currentL10n = lookupAppLocalizations(const Locale('es')));

  final readers = _readers();
  final spanish = _read(readers, 'es');

  for (final entry in {'en': catalogEn, 'pt': catalogPt}.entries) {
    test('${entry.key}: every text in the data tables is translated', () {
      final translated = _read(readers, entry.key);
      final missing = <String>{};
      for (var i = 0; i < spanish.length; i++) {
        final source = spanish[i];
        if (source.isEmpty) continue;
        // Unchanged is fine only when the dictionary says so on purpose.
        if (translated[i] == source && !entry.value.containsKey(source) && !_isFamilyMember(source, entry.value)) {
          missing.add(source);
        }
      }
      // `DUMP_CATALOG=file flutter test test/l10n/catalog_test.dart` writes what is
      // missing, one Spanish text per line, ready to be translated.
      final dump = Platform.environment['DUMP_CATALOG'];
      if (dump != null) {
        File('$dump.${entry.key}').writeAsStringSync(([...missing]..sort()).join('\n'));
      }
      expect(missing, isEmpty, reason: '${missing.length} untranslated in ${entry.key}');
    });

    test('${entry.key}: the dictionary has no leftovers', () {
      // Placeholders are written with braces and carry no accents of their own.
      for (final key in entry.value.keys) {
        expect(key.trim(), isNotEmpty);
        expect(entry.value[key]!.trim(), isNotEmpty, reason: key);
      }
    });
  }

  test('the same keys are in both dictionaries', () {
    expect(catalogEn.keys.toSet(), catalogPt.keys.toSet());
  });
}
