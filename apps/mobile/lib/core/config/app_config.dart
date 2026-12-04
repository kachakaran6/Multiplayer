import 'package:flutter/foundation.dart';

/// Centralized application configuration.
///
/// Product naming and environment endpoints live here so feature screens
/// never hardcode temporary brand names or URLs.
class AppConfig {
  const AppConfig._();

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Playroom',
  );

  static const String _configuredApiUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get apiBaseUrl {
    if (_configuredApiUrl.isNotEmpty) return _configuredApiUrl;
    return kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';
  }

  static const String deepLinkBase = String.fromEnvironment(
    'APP_DEEP_LINK_BASE',
    defaultValue: 'https://playroom.example.com/join',
  );

  static const String customScheme = String.fromEnvironment(
    'APP_CUSTOM_SCHEME',
    defaultValue: 'playroom://join',
  );
}
