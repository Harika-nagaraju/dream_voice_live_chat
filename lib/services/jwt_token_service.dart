import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JwtTokenService {
  static const String _tokenKey = 'jwt_token';
  static const String _userDataKey = 'user_data';

  /// Store JWT token
  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    debugPrint('JWT token stored successfully: ${token.length} characters');
  }

  /// Manually store a JWT token (for debugging/development purposes)
  static Future<void> manualSetToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    debugPrint('Manually stored JWT token');
  }

  /// Get stored JWT token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Clear stored JWT token
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userDataKey);
  }

  /// Check if token exists
  static Future<bool> hasToken() async {
    final token = await getToken();
    debugPrint(
      'Token availability check: ${token != null ? "Found" : "Not found"}',
    );
    return token != null && token.isNotEmpty;
  }

  /// Store user data
  static Future<void> setUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(userData));
  }

  /// Get stored user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(_userDataKey);
    if (userDataString != null) {
      try {
        return jsonDecode(userDataString) as Map<String, dynamic>?;
      } catch (e) {
        debugPrint('Error decoding user data: $e');
        return null;
      }
    }
    return null;
  }
}
