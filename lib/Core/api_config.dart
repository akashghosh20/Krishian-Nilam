class ApiConfig {
  ApiConfig._();

  static String? _overrideCustomerBaseUrl;

  /// Configure the base url for all customer endpoints at runtime.
  static void overrideCustomerBaseUrl(String url) {
    _overrideCustomerBaseUrl = url;
  }

  /// Returns the active base url for customer APIs.
  ///
  /// Precedence:
  /// 1. Runtime override via [overrideCustomerBaseUrl].
  /// 2. Compile-time dart-define `CUSTOMER_BASE_URL`.
  /// 3. Throws [StateError] if neither is provided.
  static String get customerBaseUrl {
    if (_overrideCustomerBaseUrl != null &&
        _overrideCustomerBaseUrl!.trim().isNotEmpty) {
      return _normalize(_overrideCustomerBaseUrl!);
    }

    const String valueFromEnv =
        String.fromEnvironment('CUSTOMER_BASE_URL', defaultValue: '');
    if (valueFromEnv.trim().isNotEmpty) {
      return _normalize(valueFromEnv);
    }

    throw StateError(
      'CUSTOMER_BASE_URL is not configured. '
      'Provide a value via --dart-define=CUSTOMER_BASE_URL=<url> '
      'or call ApiConfig.overrideCustomerBaseUrl at app start.',
    );
  }

  static String _normalize(String url) {
    final normalized = url.trim();
    if (normalized.endsWith('/')) {
      return normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }
}
