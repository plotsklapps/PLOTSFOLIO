import 'package:url_launcher/url_launcher.dart';

/// External social & profile URLs for Jeremy Huchshorn (`plotsklapps`).
class Utils {
  static final Uri xURL = Uri.parse('https://x.com/plotsklapps');
  static final Uri githubURL = Uri.parse('https://github.com/plotsklapps');
  static final Uri instagramURL = Uri.parse('https://instagram.com/gymply.app');

  static Future<void> launchXURL() async {
    await launchUrl(xURL, mode: LaunchMode.externalApplication);
  }

  static Future<void> launchGithubURL() async {
    await launchUrl(githubURL, mode: LaunchMode.externalApplication);
  }

  static Future<void> launchInstagramURL() async {
    await launchUrl(instagramURL, mode: LaunchMode.externalApplication);
  }
}
