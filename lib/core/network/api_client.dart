import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../app/constants/app_constants.dart';
import '../storage/local_storage.dart';
import 'api_exceptions.dart';
import 'api_response.dart';

/// HTTP Client that centralizes headers, token injection, timeout handling, and logging.
class ApiClient {
  ApiClient._();

  static Map<String, String> _buildHeaders([Map<String, String>? extraHeaders]) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final token = LocalStorage.getToken();
    if (token != null && token.isNotEmpty) {
      headers['token'] = token;
      headers['Authorization'] = 'Bearer $token';
    }

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    return headers;
  }

  /// GET request
  static Future<ApiResponse<dynamic>> get(
    String url, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      Uri uri = Uri.parse(url);
      if (queryParameters != null && queryParameters.isNotEmpty) {
        final query = queryParameters.map((k, v) => MapEntry(k, v.toString()));
        uri = uri.replace(queryParameters: query);
      }

      developer.log('GET -> $uri', name: 'ApiClient');
      final response = await http
          .get(uri, headers: _buildHeaders(headers))
          .timeout(AppConstants.connectTimeout);

      return _processResponse(response);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      developer.log('GET Error: $e', name: 'ApiClient');
      return ApiResponse.error(message: e.toString());
    }
  }

  /// POST request
  static Future<ApiResponse<dynamic>> post(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse(url);
      developer.log('POST -> $uri | Body: $body', name: 'ApiClient');

      final response = await http
          .post(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConstants.connectTimeout);

      return _processResponse(response);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      developer.log('POST Error: $e', name: 'ApiClient');
      return ApiResponse.error(message: e.toString());
    }
  }

  /// PATCH request
  static Future<ApiResponse<dynamic>> patch(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse(url);
      developer.log('PATCH -> $uri | Body: $body', name: 'ApiClient');

      final response = await http
          .patch(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConstants.connectTimeout);

      return _processResponse(response);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      developer.log('PATCH Error: $e', name: 'ApiClient');
      return ApiResponse.error(message: e.toString());
    }
  }

  /// DELETE request
  static Future<ApiResponse<dynamic>> delete(
    String url, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final uri = Uri.parse(url);
      developer.log('DELETE -> $uri', name: 'ApiClient');

      final response = await http
          .delete(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConstants.connectTimeout);

      return _processResponse(response);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      developer.log('DELETE Error: $e', name: 'ApiClient');
      return ApiResponse.error(message: e.toString());
    }
  }

  /// Standardized response parser
  static ApiResponse<dynamic> _processResponse(http.Response response) {
    developer.log(
      'Response [${response.statusCode}] <- ${response.body}',
      name: 'ApiClient',
    );

    dynamic decodedData;
    if (response.body.isNotEmpty) {
      try {
        decodedData = jsonDecode(response.body);
      } catch (_) {
        decodedData = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return ApiResponse.success(decodedData, statusCode: response.statusCode);
    } else if (response.statusCode == 401) {
      return ApiResponse.error(
        message: _extractErrorMessage(decodedData, 'Unauthorized access.'),
        statusCode: 401,
      );
    } else {
      return ApiResponse.error(
        message: _extractErrorMessage(decodedData, 'An error occurred (${response.statusCode})'),
        statusCode: response.statusCode,
      );
    }
  }

  static String _extractErrorMessage(dynamic body, String defaultMessage) {
    if (body is Map) {
      if (body['message'] != null) return body['message'].toString();
      if (body['error'] != null) return body['error'].toString();
      if (body['msg'] != null) return body['msg'].toString();
      if (body['data'] != null && body['data'] is String) return body['data'];
    }
    return defaultMessage;
  }
}
