enum ApiEnvironment { staging, production }

class ApiConfig {
  static const String stagingBaseUrl = 'https://luman-staging.microlence.com';
  static const String productionBaseUrl = 'https://luman-api-dev.microlence.com';

  static const String _envFromDartDefine =
      String.fromEnvironment('ENVIRONMENT', defaultValue: 'staging');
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
    if (_baseUrlFromDartDefine.trim().isNotEmpty) {
      return _baseUrlFromDartDefine.trim();
    }
    switch (environment) {
      case ApiEnvironment.production:
        return productionBaseUrl;
      case ApiEnvironment.staging:
        return stagingBaseUrl;
    }
  }
}
