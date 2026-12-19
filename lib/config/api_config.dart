enum ApiEnvironment { staging, production }

class ApiConfig {
  /// Default API host. Single place to change it; override at build time with
  /// `--dart-define=API_BASE_URL=https://<company>-staging.microlence.com`.
  /// All API paths stay `/api/v1/...`; only the host differs per company.
  static const String defaultBaseUrl = 'https://luman-staging.microlence.com';

  static const String stagingBaseUrl = defaultBaseUrl;
  // Production host is not decided yet; keep the default until it is.
  static const String productionBaseUrl = defaultBaseUrl;

  static const String _envFromDartDefine =
      String.fromEnvironment('ENVIRONMENT', defaultValue: 'staging');
  static const String _apiBaseUrlFromDartDefine =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
  // Legacy define name, still honoured.
  static const String _baseUrlFromDartDefine =
      String.fromEnvironment('BASE_URL', defaultValue: '');

  static ApiEnvironment get environment {
    if (_envFromDartDefine.toLowerCase() == 'production' ||
        _envFromDartDefine.toLowerCase() == 'prod') {
      return ApiEnvironment.production;
    }
    return ApiEnvironment.staging;
  }

  static String get baseUrl {
    for (final v in [_apiBaseUrlFromDartDefine, _baseUrlFromDartDefine]) {
      final t = v.trim();
      if (t.isNotEmpty) return t.endsWith('/') ? t.substring(0, t.length - 1) : t;
    }
    switch (environment) {
      case ApiEnvironment.production:
        return productionBaseUrl;
      case ApiEnvironment.staging:
        return stagingBaseUrl;
    }
  }
}
