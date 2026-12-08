import 'package:url_launcher/url_launcher.dart';

import '../data/shop_info.dart';

/// Opens external apps (WhatsApp, Instagram, phone, maps) with url_launcher.
/// Every method returns true when the link could be opened.
class LauncherService {
  LauncherService._();

  /// Attempts to open [uri] in an external app, falling back to the default
  /// platform handler (e.g. in-app browser) for HTTP/HTTPS URLs.
  static Future<bool> _open(Uri uri) async {
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (launched || !uri.scheme.startsWith('http')) {
        return launched;
      }
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }

  /// Opens a pre-filled WhatsApp chat with the boutique number.
  static Future<bool> openWhatsApp(String message) {
    final uri = Uri.parse(
      'https://wa.me/${ShopInfo.whatsappNumber}'
      '?text=${Uri.encodeComponent(message)}',
    );
    return _open(uri);
  }

  /// Opens the boutique's Instagram profile.
  static Future<bool> openInstagram() {
    return _open(Uri.parse(ShopInfo.instagramUrl));
  }

  /// Opens the phone dialer with the boutique number.
  static Future<bool> callShop() {
    return _open(Uri(scheme: 'tel', path: ShopInfo.phone));
  }

  /// Opens Google Maps searching for the boutique location.
  static Future<bool> openMap() {
    return _open(Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': ShopInfo.mapQuery},
    ));
  }
}
