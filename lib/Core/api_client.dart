import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

class ApiClient {
  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final response = await _httpClient.get(
      uri,
      headers: await _composeHeaders(
        requiresAuth: requiresAuth,
        additional: headers,
      ),
    );
    return _handleResponse(response);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final serializedBody = _encodeBody(body);
    final response = await _httpClient.post(
      uri,
      headers: await _composeHeaders(
        requiresAuth: requiresAuth,
        additional: headers,
        hasJsonBody: serializedBody != null,
      ),
      body: serializedBody,
    );
    return _handleResponse(response);
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final serializedBody = _encodeBody(body);
    final response = await _httpClient.put(
      uri,
      headers: await _composeHeaders(
        requiresAuth: requiresAuth,
        additional: headers,
        hasJsonBody: serializedBody != null,
      ),
      body: serializedBody,
    );
    return _handleResponse(response);
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final serializedBody = _encodeBody(body);
    final response = await _httpClient.patch(
      uri,
      headers: await _composeHeaders(
        requiresAuth: requiresAuth,
        additional: headers,
        hasJsonBody: serializedBody != null,
      ),
      body: serializedBody,
    );
    return _handleResponse(response);
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final serializedBody = _encodeBody(body);
    final response = await _httpClient.send(
      http.Request('DELETE', uri)
        ..headers.addAll(await _composeHeaders(
          requiresAuth: requiresAuth,
          additional: headers,
          hasJsonBody: serializedBody != null,
        ))
        ..bodyBytes = serializedBody ?? Uint8List(0),
    );
    final rawResponse = await http.Response.fromStream(response);
    return _handleResponse(rawResponse);
  }

  Future<dynamic> multipart(
    String path, {
    Map<String, String>? fields,
    List<http.MultipartFile> files = const [],
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(await _composeHeaders(
      requiresAuth: requiresAuth,
      additional: headers,
      forMultipart: true,
    ));
    if (fields != null) {
      request.fields.addAll(fields);
    }
    request.files.addAll(files);
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final base = ApiConfig.customerBaseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalizedPath')
        .replace(queryParameters: queryParameters);
  }

  Future<Map<String, String>> _composeHeaders({
    required bool requiresAuth,
    Map<String, String>? additional,
    bool hasJsonBody = true,
    bool forMultipart = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (hasJsonBody && !forMultipart) {
      headers['Content-Type'] = 'application/json';
    }

    if (requiresAuth) {
      final token = await TokenStorage.getAuthToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (additional != null) {
      headers.addAll(additional);
    }

    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final rawBody = response.body;
    final decoded = rawBody.isNotEmpty ? jsonDecode(rawBody) : null;

    if (statusCode >= 200 && statusCode < 300) {
      return decoded ?? <String, dynamic>{};
    }

    final message =
        _extractMessage(decoded) ?? 'Request failed with status $statusCode';
    throw ApiException(
      message: message,
      statusCode: statusCode,
      errors: decoded is Map<String, dynamic> ? decoded['errors'] : null,
      rawBody: rawBody,
    );
  }

  String? _extractMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return null;
  }

  Uint8List? _encodeBody(Object? body) {
    if (body == null) {
      return null;
    }
    if (body is String) {
      return Uint8List.fromList(utf8.encode(body));
    }
    return Uint8List.fromList(utf8.encode(jsonEncode(body)));
  }
}
