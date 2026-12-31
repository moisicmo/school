import 'package:school_holandes/core/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';

class WebPages {
  const WebPages._();

  static Future<void> openPrivacy() => _open(AppConfig.privacyPath);

  static Future<void> openDeleteAccount() => _open(AppConfig.deleteAccountPath);

  static Future<void> openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  static Future<void> _open(String path) {
    return openExternal('${AppConfig.webBaseUrl}$path');
  }
}
