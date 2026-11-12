import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the bundled fonts' licences to the app's licence page: Reem Kufi and
/// Readex Pro (SIL OFL 1.1) and Phosphor Icons (MIT). Packages register their
/// own; these fonts are assets of the app.
void registerFontLicenses({AssetBundle? bundle}) {
  final assets = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Reem Kufi',
      'Readex Pro',
    ], await assets.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'Phosphor Icons',
    ], await assets.loadString('assets/fonts/Phosphor-LICENSE.txt'));
  });
}
