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

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const String deepLinkBase = String.fromEnvironment(
    'APP_DEEP_LINK_BASE',
    defaultValue: 'https://playroom.example.com/join',
  );

  static const String customScheme = String.fromEnvironment(
    'APP_CUSTOM_SCHEME',
    defaultValue: 'playroom://join',
  );
}
