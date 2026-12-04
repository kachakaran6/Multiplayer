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
    defaultValue: 'https://playroom-api.141.148.214.132.sslip.io',
  );

  static String get apiBaseUrl => _configuredApiUrl;

  static const String deepLinkBase = String.fromEnvironment(
    'APP_DEEP_LINK_BASE',
    defaultValue: 'https://playroom-api.141.148.214.132.sslip.io/join',
  );

  static const String customScheme = String.fromEnvironment(
    'APP_CUSTOM_SCHEME',
    defaultValue: 'playroom://join',
  );
}
