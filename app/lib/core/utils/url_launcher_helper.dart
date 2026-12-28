import 'package:url_launcher/url_launcher.dart';

abstract final class UrlLauncherHelper {
  static Future<bool> openInAppBrowser(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return false;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.inAppBrowserView,
        browserConfiguration: const BrowserConfiguration(showTitle: true),
      );
      if (launched) return true;
    } on Exception {
      // Fallback to external browser below when Custom Tabs are unavailable.
    }

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
