import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static const String _fallbackApiBaseUrl = 'https://api.tubepilot.shop/api';
  static const String _fallbackShareBaseUrl =
      'https://play.google.com/store/apps/details?id=com.tubepilot.app';
  static const String _fallbackGoogleServerClientId =
      '348714273929-gaopmum3t87momtn46etsbiafkkopqoa.apps.googleusercontent.com';
  static const String _fallbackOneSignalAppId =
      '205c5c05-ad00-4e06-a8f4-d7ff9245ccfd';

  static String get apiBaseUrl =>
      _normalizeBaseUrl(dotenv.env['API_BASE_URL']?.trim() ?? _fallbackApiBaseUrl);
  static String get shareBaseUrl =>
      dotenv.env['SHARE_BASE_URL']?.trim() ?? _fallbackShareBaseUrl;
  static String get googleServerClientId =>
      dotenv.env['GOOGLE_SERVER_CLIENT_ID']?.trim() ??
      _fallbackGoogleServerClientId;
  static String get oneSignalAppId =>
      dotenv.env['ONESIGNAL_APP_ID']?.trim() ?? _fallbackOneSignalAppId;

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return _fallbackApiBaseUrl;
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }
    
  static const int diamondCostPerUpload = 10;
  static const int freeUploadsPerMonth = 20;
}