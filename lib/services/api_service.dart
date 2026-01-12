import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../services/api_endpoint.dart';
import '../services/jwt_token_service.dart';

// Import TimeoutException from dart:async

class ApiService {
  static const String _contentType = 'application/json';
  static const Duration _timeout = Duration(seconds: 30);

  // HTTP GET request
  static Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(ApiEndpoint.baseUrl + endpoint);
    final requestHeaders = _getDefaultHeaders();

    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      final response = await http
          .get(url, headers: requestHeaders)
          .timeout(_timeout);
      _logRequest('GET', url.toString(), null, response.statusCode);
      return response;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // HTTP POST request
  static Future<http.Response> post(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(ApiEndpoint.baseUrl + endpoint);
    final requestHeaders = _getDefaultHeaders();

    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      final response = await http
          .post(
            url,
            headers: requestHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);
      _logRequest('POST', url.toString(), body, response.statusCode);
      return response;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // HTTP PUT request
  static Future<http.Response> put(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(ApiEndpoint.baseUrl + endpoint);
    final requestHeaders = _getDefaultHeaders();

    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      final response = await http
          .put(
            url,
            headers: requestHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);
      _logRequest('PUT', url.toString(), body, response.statusCode);
      return response;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // HTTP DELETE request
  static Future<http.Response> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(ApiEndpoint.baseUrl + endpoint);
    final requestHeaders = _getDefaultHeaders();

    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      final response = await http
          .delete(url, headers: requestHeaders)
          .timeout(_timeout);
      _logRequest('DELETE', url.toString(), null, response.statusCode);
      return response;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // HTTP PATCH request
  static Future<http.Response> patch(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(ApiEndpoint.baseUrl + endpoint);
    final requestHeaders = _getDefaultHeaders();

    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      final response = await http
          .patch(
            url,
            headers: requestHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);
      _logRequest('PATCH', url.toString(), body, response.statusCode);
      return response;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // File upload method
  static Future<http.Response> uploadFile(
    String endpoint,
    File file,
    String fieldName, {
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(ApiEndpoint.baseUrl + endpoint);
    final request = http.MultipartRequest('POST', url);

    if (headers != null) {
      request.headers.addAll(headers);
    }

    // Add file to request
    final mimeType = lookupMimeType(file.path);
    final extension = mimeType?.split('/')[1] ?? 'jpg';
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';

    final fileBytes = await file.readAsBytes();
    final multipartFile = http.MultipartFile.fromBytes(
      fieldName,
      fileBytes,
      filename: fileName,
      contentType: MediaType.parse(mimeType ?? 'image/jpeg'),
    );

    request.files.add(multipartFile);

    try {
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);
      _logRequest('UPLOAD', url.toString(), {
        'file': fileName,
      }, response.statusCode);
      return response;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Get default headers
  static Map<String, String> _getDefaultHeaders() {
    Map<String, String> headers = {
      'Content-Type': _contentType,
      'Accept': _contentType,
      'User-Agent': 'DreamVoiceApp/1.0',
    };

    // Add authorization header if token exists
    // Note: We'll import JwtTokenService in the method that needs it
    return headers;
  }

  // Get headers with authorization
  static Future<Map<String, String>> getAuthHeaders() async {
    Map<String, String> headers = _getDefaultHeaders();
    try {
      String? token = await _getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      print('Error getting auth headers: $e');
    }
    return headers;
  }

  // Helper method to get token
  static Future<String?> _getToken() async {
    try {
      return await JwtTokenService.getToken();
    } catch (e) {
      print('Error getting token: $e');
      return null;
    }
  }

  // Error handling
  static void _handleError(dynamic error) {
    if (error is SocketException) {
      print('No Internet connection: $error');
      throw Exception('No Internet connection');
    } else if (error is TimeoutException ||
        error.toString().contains('timeout')) {
      print('Request timeout: $error');
      throw Exception('Request timeout');
    } else {
      print('An error occurred: $error');
      throw Exception('An error occurred: $error');
    }
  }

  // Logging
  static void _logRequest(
    String method,
    String url,
    dynamic body,
    int statusCode,
  ) {
    print('API Request: $method $url');
    if (body != null) {
      print('Request Body: $body');
    }
    print('Response Status: $statusCode');
  }

  // Helper method to check if response is successful
  static bool isSuccessful(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }

  // Helper method to parse JSON response
  static Map<String, dynamic>? parseJsonResponse(String responseBody) {
    try {
      // Check if response is HTML (indicating server error)
      if (responseBody.startsWith('<!DOCTYPE html>') ||
          responseBody.contains('<html') ||
          responseBody.contains('<body') ||
          responseBody.contains('<title')) {
        print('Received HTML response instead of JSON, likely server error');
        print('Response body: $responseBody');
        return null;
      }

      return jsonDecode(responseBody);
    } catch (e) {
      print('Error parsing JSON response: $e');
      print('Response body: $responseBody');
      return null;
    }
  }
}
