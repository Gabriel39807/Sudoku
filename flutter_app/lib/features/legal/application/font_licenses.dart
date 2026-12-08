import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The bundled fonts, with the copyright line each file carries.
const _fonts = {
  'Baloo2': 'Copyright 2019 The Baloo 2 Project Authors (https://github.com/EkType/Baloo2)',
  'Fredoka': 'Copyright 2016 The Fredoka Project Authors (https://github.com/hafontia/Fredoka-One)',
};

bool _registered = false;

/// The SIL Open Font License asks for itself and the copyright to travel with
/// the app; this adds both to the licenses page.
void registerFontLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/licenses/OFL.txt');
    for (final MapEntry(:key, :value) in _fonts.entries) {
      yield LicenseEntryWithLineBreaks([key], '$value\n\n$license');
    }
  });
}
