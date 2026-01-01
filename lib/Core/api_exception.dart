class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.errors,
    this.rawBody,
  });

  final String message;
  final int? statusCode;
  final dynamic errors;
  final String? rawBody;

  @override
  String toString() {
    final codePart = statusCode != null ? ' (status: $statusCode)' : '';
    return 'ApiException$codePart: $message';
  }
}
