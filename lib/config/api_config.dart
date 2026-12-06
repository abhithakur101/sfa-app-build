enum ApiEnvironment { staging, production }

class ApiConfig {
  static const String stagingBaseUrl = 'https://api-staging.rahulpatel.online';
  static const String productionBaseUrl = 'https://api.rahulpatel.online';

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
