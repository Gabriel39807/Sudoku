import '../../../l10n/catalog/catalog.dart';

/// The facts the legal texts depend on. Fill the pending ones before publishing.
class LegalInfo {
  LegalInfo._();

  static const appName = 'Sugardoku';

  /// Who answers for the game: the same name as the Google Play developer.
  static const String? developerName = null;

  /// Public address for privacy requests and support.
  static const String? contactEmail = null;

  static const country = 'Colombia';
  static const minimumAge = 13;
  static const effectiveDate = '5 de diciembre de 2026';
  static const version = '0.1.0';

  static String get responsible => developerName ?? tr('[PENDIENTE: nombre del responsable]');
  static String get contact => contactEmail ?? tr('[PENDIENTE: correo de contacto]');

  /// "In force since …", in the language of the moment.
  static String get effectiveText => trf('Vigente desde el {date}.', {'date': tr(effectiveDate)});

  /// What is still missing to publish.
  static List<String> get missing => [
        if (developerName == null) 'nombre del responsable',
        if (contactEmail == null) 'correo de contacto',
      ];
}
