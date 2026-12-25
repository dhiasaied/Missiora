/// Settings chosen when the app is built, with `--dart-define`.
class AppConfig {
  const AppConfig({
    this.apiBaseUrl = '',
    this.tileUrl = '',
    this.tileAttribution = '',
    this.tileOffline = false,
    this.firebaseApiKey = '',
    this.firebaseAppId = '',
    this.firebaseSenderId = '',
    this.firebaseProjectId = '',
  });

  const AppConfig.fromEnvironment()
      : this(
          apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
          tileUrl: const String.fromEnvironment('TILE_URL'),
          tileAttribution: const String.fromEnvironment('TILE_ATTRIBUTION'),
          tileOffline: const bool.fromEnvironment('TILE_OFFLINE'),
          firebaseApiKey: const String.fromEnvironment('FIREBASE_API_KEY'),
          firebaseAppId: const String.fromEnvironment('FIREBASE_APP_ID'),
          firebaseSenderId: const String.fromEnvironment('FIREBASE_SENDER_ID'),
          firebaseProjectId: const String.fromEnvironment('FIREBASE_PROJECT_ID'),
        );

  final String apiBaseUrl;

  /// Raster tile template with `{z}`, `{x}` and `{y}`.
  final String tileUrl;
  final String tileAttribution;

  /// True only when the tile provider's terms allow keeping tiles for offline
  /// use. The public OpenStreetMap server does not.
  final bool tileOffline;

  final String firebaseApiKey;
  final String firebaseAppId;
  final String firebaseSenderId;
  final String firebaseProjectId;

  /// Without a server address the app runs on the built-in mock.
  bool get isMock => apiBaseUrl.isEmpty;

  bool get hasFirebase =>
      firebaseApiKey.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseSenderId.isNotEmpty &&
      firebaseProjectId.isNotEmpty;

  static const _localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

  /// Throws when the server address would send credentials in the clear.
  void validate() {
    if (isMock) return;
    final uri = Uri.parse(apiBaseUrl);
    final local = uri.scheme == 'http' && _localHosts.contains(uri.host);
    if (uri.scheme != 'https' && !local) {
      throw StateError('API_BASE_URL must use https (http is accepted for localhost only).');
    }
  }
}
