/// Non-secret build settings from `--dart-define-from-file=config/app.json`
/// («إعدادات مش سرية بس»). Anything here can be read out of the app, so no
/// keys, ever.
abstract final class AppConfig {
  /// API Gateway base URL, e.g. https://abc.execute-api.eu-central-1.amazonaws.com/
  /// Empty = no backend yet; events stay queued on the device.
  static const String apiBaseUrl = String.fromEnvironment('PAPO_API_URL');

  /// CloudFront base URL for content and audio packs («الصوت من CDN»).
  static const String cdnBaseUrl = String.fromEnvironment('PAPO_CDN_URL');

  static const int appBuild = int.fromEnvironment(
    'PAPO_APP_BUILD',
    defaultValue: 1,
  );

  static bool get hasBackend => apiBaseUrl.isNotEmpty;
}
