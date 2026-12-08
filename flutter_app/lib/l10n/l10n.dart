import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// The languages the game speaks, in the order the picker shows them.
const supportedLocales = [Locale('es'), Locale('en'), Locale('pt')];

/// What the game falls back to when the phone speaks something we do not.
const fallbackLocale = Locale('en');

/// Each language written in itself, as the picker shows it.
const languageNames = {'es': 'Español', 'en': 'English', 'pt': 'Português (Brasil)'};

/// The language to use for a phone set to [device]: the same language whatever
/// the region (Mexican Spanish and Spanish Spanish both get Spanish), or
/// English when we do not have it.
Locale resolveLocale(Locale? device, Iterable<Locale> supported) {
  if (device == null) return fallbackLocale;
  for (final locale in supported) {
    if (locale.languageCode == device.languageCode) return locale;
  }
  return fallbackLocale;
}

extension L10nContext on BuildContext {
  /// The texts of the game in the current language. Without the localization
  /// delegates (a bare test app) it speaks Spanish, the language they were
  /// written in.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ?? _spanish;
}

final AppLocalizations _spanish = lookupAppLocalizations(const Locale('es'));

/// The texts in the language the app is using right now, for code that has no
/// [BuildContext] (helpers, notices). Widgets should prefer `context.l10n`.
/// Kept up to date by [appLocalizationsDelegates] every time a language loads.
AppLocalizations currentL10n = _spanish;

class _SyncedDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _SyncedDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) {
    // Synchronous, like the generated delegate: the new language is on screen
    // in the same frame, with no flash of the old one.
    final loaded = lookupAppLocalizations(locale);
    currentL10n = loaded;
    return SynchronousFuture<AppLocalizations>(loaded);
  }

  @override
  bool shouldReload(_SyncedDelegate old) => false;
}

/// Use these (not `AppLocalizations.localizationsDelegates`) in every app that
/// shows the game, so [currentL10n] follows the language.
final List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  const _SyncedDelegate(),
  ...AppLocalizations.localizationsDelegates.where((d) => d is! LocalizationsDelegate<AppLocalizations>),
];
