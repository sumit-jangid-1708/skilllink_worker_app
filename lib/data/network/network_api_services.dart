import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../app_exceptions.dart';
import '../storage/app_storage.dart';
import 'base_api_services.dart';

class NetworkApiServices extends BaseApiServices {
  final http.Client _client;

  NetworkApiServices({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (requiresAuth) {
      final token = AppStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  @override
  Future<dynamic> getApi(String url, {bool requiresAuth = true}) async {
    try {
      final uri = Uri.parse(url);
      _logRequest('GET', uri);
      final response = await _client
          .get(uri, headers: await _getHeaders(requiresAuth: requiresAuth))
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw InternetExceptions('Please check your internet connection.');
    } on TimeoutException {
      throw RequestTimeOut('The server took too long to respond.');
    }
  }

  @override
  Future<dynamic> postApi(data, String url, {bool requiresAuth = false}) async {
    try {
      final uri = Uri.parse(url);
      _logRequest('POST', uri, body: data, redactOtp: true);
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      headers['Content-Type'] = 'application/json';
      final response = await _client
          .post(uri, headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw InternetExceptions('Please check your internet connection.');
    } on TimeoutException {
      throw RequestTimeOut('The server took too long to respond.');
    }
  }

  @override
  Future<dynamic> patchApi(data, String url) async {
    try {
      final uri = Uri.parse(url);
      _logRequest('PATCH', uri, body: data, redactOtp: true);
      final headers = await _getHeaders();
      headers['Content-Type'] = 'application/json';
      final response = await _client
          .patch(uri, headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw InternetExceptions('Please check your internet connection.');
    } on TimeoutException {
      throw RequestTimeOut('The server took too long to respond.');
    }
  }

  Future<dynamic> deleteApi(String url) async {
    try {
      final uri = Uri.parse(url);
      _logRequest('DELETE', uri);
      final response = await _client
          .delete(uri, headers: await _getHeaders())
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw InternetExceptions('Please check your internet connection.');
    } on TimeoutException {
      throw RequestTimeOut('The server took too long to respond.');
    }
  }

  Future<dynamic> multipartApi(
    String method,
    Map<String, String> data,
    String url,
    Map<String, String> files,
  ) async {
    try {
      final uri = Uri.parse(url);
      _logRequest(
        method,
        uri,
        body: <String, dynamic>{
          'fields': data,
          'file_fields': files.keys.toList(),
        },
        redactOtp: true,
      );
      final request = http.MultipartRequest(method, uri);
      request.headers.addAll(await _getHeaders());
      request.fields.addAll(data);
      for (final file in files.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(file.key, file.value),
        );
      }
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 30)),
      );
      return _processResponse(response);
    } on SocketException {
      throw InternetExceptions('Please check your internet connection.');
    } on TimeoutException {
      throw RequestTimeOut('The upload took too long. Please try again.');
    }
  }

  dynamic _processResponse(http.Response response) {
    _logResponse(response);
    return returnResponse(response);
  }

  void _logRequest(
    String method,
    Uri uri, {
    Object? body,
    bool redactOtp = false,
  }) {
    if (!kDebugMode) return;
    debugPrint('[SkillLink API] --> $method $uri');
    if (body != null) {
      debugPrint(
        '[SkillLink API] request: ${_logPayload(body, redactOtp: redactOtp)}',
      );
    }
  }

  void _logResponse(http.Response response) {
    if (!kDebugMode) return;
    final payload = response.body.trim().isEmpty
        ? <String, dynamic>{}
        : _decode(response.body);
    debugPrint(
      '[SkillLink API] <-- ${response.statusCode} ${response.request?.url ?? ''}',
    );
    debugPrint('[SkillLink API] response: ${_logPayload(payload)}');
  }
}

String _logPayload(Object? value, {bool redactOtp = false}) {
  final safeValue = _sanitizeForLog(value, redactOtp: redactOtp);
  final encoded = jsonEncode(safeValue);
  return encoded.length > 4000
      ? '${encoded.substring(0, 4000)}... [truncated]'
      : encoded;
}

Object? _sanitizeForLog(Object? value, {bool redactOtp = false, String? key}) {
  final normalizedKey = key?.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  if (normalizedKey != null &&
      (normalizedKey.contains('token') ||
          normalizedKey == 'access' ||
          normalizedKey == 'refresh' ||
          normalizedKey == 'authorization' ||
          normalizedKey == 'password' ||
          normalizedKey == 'secret' ||
          normalizedKey == 'code' ||
          (redactOtp && normalizedKey == 'otp'))) {
    return '[REDACTED]';
  }
  if (normalizedKey == 'phonenumber' && value is String) {
    return value.length < 4
        ? '[REDACTED]'
        : '***${value.substring(value.length - 2)}';
  }
  if (value is Map) {
    return value.map(
      (mapKey, mapValue) => MapEntry(
        '$mapKey',
        _sanitizeForLog(mapValue, redactOtp: redactOtp, key: '$mapKey'),
      ),
    );
  }
  if (value is Iterable) {
    return value
        .map((item) => _sanitizeForLog(item, redactOtp: redactOtp))
        .toList();
  }
  return value;
}

dynamic returnResponse(http.Response response) {
  final dynamic data = response.body.trim().isEmpty
      ? <String, dynamic>{}
      : _decode(response.body);
  if (response.statusCode >= 200 && response.statusCode < 300) return data;

  final message = _errorMessage(data, response.statusCode);
  switch (response.statusCode) {
    case 401:
      throw UnauthorizedException(message);
    case 403:
    case 404:
    case 409:
    case 422:
    case 429:
      throw FetchDataException(message);
    default:
      if (response.statusCode >= 500) throw ServerException(message);
      throw FetchDataException(message);
  }
}

dynamic _decode(String body) {
  try {
    return jsonDecode(body);
  } on FormatException {
    return body;
  }
}

String _errorMessage(dynamic data, int statusCode) {
  if (data is Map) {
    for (final key in ['detail', 'error', 'message']) {
      final value = data[key];
      if (value != null && '$value'.trim().isNotEmpty) return '$value';
    }
    final messages = <String>[];
    data.forEach((key, value) {
      if (value is List) {
        messages.addAll(value.map((item) => '$item'));
      } else {
        messages.add('$value');
      }
    });
    if (messages.isNotEmpty) return messages.join('\n');
  }
  if (data is List && data.isNotEmpty) return data.join('\n');
  if (data is String && data.trim().isNotEmpty) return data;
  return 'Request failed ($statusCode). Please try again.';
}
