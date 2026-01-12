import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/api_endpoint.dart';
import '../services/api_controller.dart';
import '../services/jwt_token_service.dart';
import '../services/new_auth_service.dart';
import 'package:flutter/foundation.dart';

class SessionService {
  /// Validate the current session by calling the validate-session API
  static Future<bool> validateSession() async {
    try {
      debugPrint('Starting session validation...');

      // Use the new auth service which handles the JWT token internally
      final authService = NewAuthService();
      final result = await authService.isSessionValid();

      debugPrint('Session validation result: $result');

      return result; // Return true if validation was successful
    } catch (e) {
      debugPrint('Session validation error: $e');
      return false;
    }
  }
}
