import 'package:url_launcher/url_launcher.dart';

class ContactLauncher {
  static Future<void> call(String phoneNumber) async {
    final sanitized = phoneNumber.trim();
    if (sanitized.isEmpty) {
      throw Exception('This contact does not have a phone number yet.');
    }

    final uri = Uri(scheme: 'tel', path: sanitized);
    final didLaunch = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!didLaunch) {
      throw Exception('Unable to open the phone dialer on this device.');
    }
  }

  static Future<void> email(String emailAddress) async {
    final sanitized = emailAddress.trim();
    if (sanitized.isEmpty) {
      throw Exception('This contact does not have an email address yet.');
    }

    final uri = Uri(scheme: 'mailto', path: sanitized);
    final didLaunch = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!didLaunch) {
      throw Exception('Unable to open the mail app on this device.');
    }
  }
}
