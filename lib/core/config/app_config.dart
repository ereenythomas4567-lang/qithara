/// Build-time configuration. Values are injected with --dart-define
/// (see docs/ENVIRONMENT.md). No secrets are ever embedded in source.
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'QITHARA_API_BASE_URL',
    defaultValue: '',
  );

  static const bool firebaseEnabled = bool.fromEnvironment(
    'QITHARA_FIREBASE_ENABLED',
    defaultValue: false,
  );

  static const String flavor = String.fromEnvironment(
    'QITHARA_FLAVOR',
    defaultValue: 'dev',
  );

  static bool get hasApi => apiBaseUrl.isNotEmpty;

  static Map<String, String> asMap() => {
        'apiBaseUrl': apiBaseUrl,
        'firebaseEnabled': firebaseEnabled.toString(),
        'flavor': flavor,
      };
}
