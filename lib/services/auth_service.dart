import 'dart:convert';
import 'dart:async';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'api_controller.dart';
import 'jwt_token_service.dart';

/// DEPRECATED: Use NewAuthService instead
/// This service represents the old authentication flow
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Rate limiting constants
  static const int _maxOtpAttempts = 3;
  static const int _maxLoginAttempts = 5;
  static const Duration _cooldownDuration = Duration(minutes: 5);

  /// Check if user has set a password
  Future<bool> hasPasswordSet() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data()?['passwordSet'] ?? false;
    } catch (e) {
      debugPrint('Error checking password status: $e');
      return false;
    }
  }

  /// Store password hash in Firestore
  Future<void> setPassword(String password) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final passwordHash = _hashPassword(password);

    await _firestore.collection('users').doc(user.uid).set({
      'passwordSet': true,
      'passwordHash': passwordHash,
      'lastLoginAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Verify password against stored hash
  Future<bool> verifyPassword(String password) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      final storedHash = doc.data()?['passwordHash'];

      if (storedHash == null) return false;

      final inputHash = _hashPassword(password);
      return storedHash == inputHash;
    } catch (e) {
      debugPrint('Error verifying password: $e');
      return false;
    }
  }

  /// Login with mobile number and password
  Future<bool> loginWithPassword(String phoneNumber, String password) async {
    // Find user by phone number in Firestore
    final userQuery = await _firestore
        .collection('users')
        .where('phoneNumber', isEqualTo: phoneNumber)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      throw Exception('User not found');
    }

    final userDoc = userQuery.docs.first;
    final userId = userDoc.id;
    final hasPassword = userDoc.data()['passwordSet'] ?? false;

    if (!hasPassword) {
      throw Exception('Password not set for this user');
    }

    // Check login attempts
    await _checkAndIncrementLoginAttempts(userId);

    // Verify password
    final storedHash = userDoc.data()['passwordHash'];
    final inputHash = _hashPassword(password);
    final isPasswordValid = storedHash == inputHash;

    if (!isPasswordValid) {
      await _incrementLoginAttempts(userId);
      throw Exception('Invalid password');
    }

    // Reset login attempts on success
    await _resetLoginAttempts(userId);

    // Update last login
    await _firestore.collection('users').doc(userId).update({
      'lastLoginAt': FieldValue.serverTimestamp(),
    });

    // Also call the API login to get JWT token
    Map<String, dynamic>? result;
    try {
      result = await ApiController.login(phoneNumber);
      print('AuthService login API result: $result');
    } catch (e) {
      print('Login API call failed: $e');
      // Continue with login even if API call fails
    }

    if (result != null) {
      // Comprehensive token extraction - check multiple possible field names and nested structures
      String? token;

      // Direct token fields
      if (result.containsKey('token')) {
        token = result['token'];
      } else if (result.containsKey('authToken')) {
        token = result['authToken'];
      } else if (result.containsKey('accessToken')) {
        token = result['accessToken'];
      } else if (result.containsKey('data') && result['data'] is Map) {
        // Nested in data object
        final data = result['data'] as Map<String, dynamic>;
        if (data.containsKey('token')) {
          token = data['token'];
        } else if (data.containsKey('authToken')) {
          token = data['authToken'];
        } else if (data.containsKey('accessToken')) {
          token = data['accessToken'];
        }
      } else if (result.containsKey('user') && result['user'] is Map) {
        // Nested in user object
        final user = result['user'] as Map<String, dynamic>;
        if (user.containsKey('token')) {
          token = user['token'];
        } else if (user.containsKey('authToken')) {
          token = user['authToken'];
        } else if (user.containsKey('accessToken')) {
          token = user['accessToken'];
        }
      } else if (result.containsKey('response') && result['response'] is Map) {
        // Nested in response object
        final response = result['response'] as Map<String, dynamic>;
        if (response.containsKey('token')) {
          token = response['token'];
        } else if (response.containsKey('authToken')) {
          token = response['authToken'];
        } else if (response.containsKey('accessToken')) {
          token = response['accessToken'];
        }
      }

      if (token != null && token.isNotEmpty) {
        // Store the JWT token
        await JwtTokenService.setToken(token);
        debugPrint(
          'JWT token stored successfully after login: ${token.length} chars',
        );
      } else {
        debugPrint('No token found in API response');
        debugPrint('Available keys in response: ${result.keys.toList()}');
        debugPrint('Full response: $result');
      }
    } else {
      debugPrint('Login API returned null or failed');
    }

    // Return true to indicate successful login
    return true;
  }

  /// Check if user needs to set a password (first time login)
  Future<bool> needsPasswordSetup() async {
    final user = _auth.currentUser;
    if (user == null)
      return true; // If no user, they need to set password after first OTP

    // Check if user has already set a password
    final hasPassword = await hasPasswordSet();
    return !hasPassword;
  }

  /// Sign out and clear session
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Check if user is signed in
  bool isUserSignedIn() {
    return _auth.currentUser != null;
  }

  /// Hash password using SHA256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Check and increment OTP attempts for rate limiting
  Future<void> checkAndIncrementOtpAttempts(String phoneNumber) async {
    final doc = await _firestore
        .collection('otp_attempts')
        .doc(phoneNumber)
        .get();
    final data = doc.data() ?? {};

    final attempts = data['attempts'] ?? 0;
    final lastAttempt = data['lastAttempt'] as Timestamp?;

    // Check if cooldown period has passed
    if (lastAttempt != null) {
      final now = DateTime.now();
      final lastAttemptDate = lastAttempt.toDate();
      if (now.difference(lastAttemptDate) < _cooldownDuration) {
        if (attempts >= _maxOtpAttempts) {
          throw Exception('Too many OTP attempts. Please try again later.');
        }
      } else {
        // Reset attempts after cooldown
        await _firestore.collection('otp_attempts').doc(phoneNumber).set({
          'attempts': 1,
          'lastAttempt': FieldValue.serverTimestamp(),
        });
        return;
      }
    }

    await _firestore.collection('otp_attempts').doc(phoneNumber).set({
      'attempts': attempts + 1,
      'lastAttempt': FieldValue.serverTimestamp(),
    });
  }

  /// Reset OTP attempts after successful verification
  Future<void> resetOtpAttempts(String phoneNumber) async {
    await _firestore.collection('otp_attempts').doc(phoneNumber).delete();
  }

  /// Check and increment login attempts
  Future<void> _checkAndIncrementLoginAttempts(String userId) async {
    final doc = await _firestore.collection('login_attempts').doc(userId).get();
    final data = doc.data() ?? {};

    final attempts = data['attempts'] ?? 0;
    final lastAttempt = data['lastAttempt'] as Timestamp?;

    // Check if cooldown period has passed
    if (lastAttempt != null) {
      final now = DateTime.now();
      final lastAttemptDate = lastAttempt.toDate();
      if (now.difference(lastAttemptDate) < _cooldownDuration) {
        if (attempts >= _maxLoginAttempts) {
          throw Exception('Too many login attempts. Please try again later.');
        }
      } else {
        // Reset attempts after cooldown
        await _firestore.collection('login_attempts').doc(userId).set({
          'attempts': 1,
          'lastAttempt': FieldValue.serverTimestamp(),
        });
        return;
      }
    }

    await _firestore.collection('login_attempts').doc(userId).set({
      'attempts': attempts + 1,
      'lastAttempt': FieldValue.serverTimestamp(),
    });
  }

  /// Increment login attempts (for failed login)
  Future<void> _incrementLoginAttempts(String userId) async {
    final doc = await _firestore.collection('login_attempts').doc(userId).get();
    final attempts = (doc.data()?['attempts'] ?? 0) + 1;

    await _firestore.collection('login_attempts').doc(userId).set({
      'attempts': attempts,
      'lastAttempt': FieldValue.serverTimestamp(),
    });
  }

  /// Reset login attempts (for successful login)
  Future<void> _resetLoginAttempts(String userId) async {
    await _firestore.collection('login_attempts').doc(userId).delete();
  }

  /// Register user with backend API
  Future<Map<String, dynamic>?> registerUser({
    required String uid,
    required String name,
    required String username,
    required String email,
    required String mobile,
    required String gender,
    required String dob,
    required String country,
    String? bio,
    required String fcmToken,
  }) async {
    try {
      final result = await ApiController.registerCompleteProfile(
        uid: uid,
        name: name,
        username: username,
        email: email,
        mobile: mobile,
        gender: gender,
        dob: dob,
        country: country,
        bio: bio,
        fcmToken: fcmToken,
      );

      if (result != null) {
        debugPrint('Registration successful: $result');
        return result;
      } else {
        debugPrint('Registration failed');
        return null;
      }
    } catch (e) {
      debugPrint('Registration API error: $e');
      return null;
    }
  }
}
