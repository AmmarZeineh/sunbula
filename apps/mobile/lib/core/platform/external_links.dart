import 'package:url_launcher/url_launcher.dart';

/// Opens links outside the app, such as a WhatsApp message.
abstract interface class ExternalLinks {
  /// Opens [uri] in the app that handles it; false when none could.
  Future<bool> open(Uri uri);
}

/// [ExternalLinks] through url_launcher.
class UrlLauncherLinks implements ExternalLinks {
  const UrlLauncherLinks();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
