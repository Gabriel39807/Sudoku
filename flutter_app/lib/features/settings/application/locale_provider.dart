import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../l10n/l10n.dart';

/// The language the player chose, or null for "the phone's".
final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

class LocaleNotifier extends Notifier<Locale?> {
  static const _key = 'app_language';

  late Future<void> _ready;
  bool _disposed = false;

  /// Completes when the saved choice has been read.
  Future<void> get ready => _ready;

  @override
  Locale? build() {
    ref.onDispose(() => _disposed = true);
    _ready = _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (_disposed) return;
    for (final locale in supportedLocales) {
      if (locale.languageCode == code) {
        state = locale;
        return;
      }
    }
  }

  /// [locale] null goes back to following the phone.
  Future<void> choose(Locale? locale) async {
    await _ready;
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.languageCode);
    }
  }
}
