import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/api_controller.dart';
import '../services/jwt_token_service.dart';

class NewAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Rate limiting constants
  static const int _maxOtpAttempts = 3;
  static const int _maxLoginAttempts = 5;
  static const Duration _cooldownDuration = Duration(minutes: 5);

  /// Check if user needs to set a password (first time login)
  Future<bool> needsPasswordSetup(String mobileNumber) async {
    // Check if user exists in Firestore and has password set
    final userQuery = await _firestore
        .collection('users')
        .where('phoneNumber', isEqualTo: mobileNumber)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      // User doesn't exist, this is a first-time login
      return true;
    }

    final userDoc = userQuery.docs.first;
    final hasPassword = userDoc.data()['passwordSet'] ?? false;
    return !hasPassword;
  }

  /// First time user registration/login flow - uses Firebase phone auth
  /// This method should be called when we need to initiate the OTP flow
  Future<void> registerOrLoginWithOtp(
    String mobileNumber, {
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(FirebaseAuthException error) onVerificationFailed,
    required void Function(String verificationId) codeAutoRetrievalTimeout,
    required void Function(PhoneAuthCredential) verificationCompleted,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: mobileNumber,
        verificationCompleted: verificationCompleted,
        verificationFailed: onVerificationFailed,
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      debugPrint('Send OTP error: $e');
      rethrow;
    }
  }

  /// Verify OTP and get JWT token
  Future<Map<String, dynamic>?> verifyOtpAndLogin(
    String mobileNumber,
    String otp,
  ) async {
    try {
      final response = await ApiController.verifyOtp(mobileNumber, otp);

      if (response != null) {
        // Extract token and check if first login
        String? token = _extractToken(response);

        // Check if password is set to determine if first login
        bool isFirstLogin = true;
        if (response['recordList'] != null &&
            response['recordList'].length > 0) {
          bool? isPasswordSet = response['recordList'][0]['isPasswordSet'];
          if (isPasswordSet != null) {
            isFirstLogin =
                !isPasswordSet; // If password is not set, it's first login
          }
        }

        // Also check other possible response formats
        if (isFirstLogin) {
          bool? isPasswordSetInRoot = response['isPasswordSet'];
          if (isPasswordSetInRoot != null) {
            isFirstLogin = !isPasswordSetInRoot;
          }
        }

        // Also check legacy fields
        if (isFirstLogin) {
          isFirstLogin =
              response['is_first_login'] ?? response['isFirstLogin'] ?? true;
        }

        if (token != null && token.isNotEmpty) {
          await JwtTokenService.setToken(token);
        }

        // Return response with token and first login status
        return {
          'jwt_token': token,
          'is_first_login': isFirstLogin,
          ...response,
        };
      }

      return response;
    } catch (e) {
      debugPrint('Verify OTP error: $e');
      rethrow;
    }
  }

  /// Set password for first time user
  Future<bool> setPassword(String password) async {
    try {
      final token = await JwtTokenService.getToken();
      if (token == null) {
        throw Exception('No JWT token available');
      }

      final response = await ApiController.setPassword(password, token);

      if (response != null && response['success'] == true) {
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Set password error: $e');
      rethrow;
    }
  }

  /// Login with mobile number and password
  Future<Map<String, dynamic>?> loginWithPassword(
    String mobileNumber,
    String password,
  ) async {
    try {
      final response = await ApiController.login(mobileNumber);

      if (response != null) {
        String? token = _extractToken(response);
        if (token != null && token.isNotEmpty) {
          await JwtTokenService.setToken(token);
        }

        // Extract is_first_login status from response
        bool isFirstLogin = true;
        if (response['recordList'] != null &&
            response['recordList'].length > 0) {
          bool? isPasswordSet = response['recordList'][0]['isPasswordSet'];
          if (isPasswordSet != null) {
            isFirstLogin =
                !isPasswordSet; // If password is not set, it's first login
          }
        }

        // Add is_first_login to response
        response['is_first_login'] = isFirstLogin;
      }

      return response;
    } catch (e) {
      debugPrint('Login with password error: $e');
      // Don't retry on server errors - rethrow to let UI handle appropriately
      rethrow;
    }
  }

  /// Register complete profile
  Future<Map<String, dynamic>?> registerCompleteProfile({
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
      debugPrint('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  /// Sign out and clear session
  Future<void> signOut() async {
    await _auth.signOut();
    await JwtTokenService.clearToken();
  }

  /// Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Check if user is signed in
  bool isUserSignedIn() {
    return _auth.currentUser != null;
  }

  /// Extract token from response in various possible formats
  String? _extractToken(Map<String, dynamic> response) {
    String? token;

    // First check recordList[0].token (as per API spec)
    if (response['recordList'] != null && response['recordList'].length > 0) {
      token = response['recordList'][0]['token'] as String?;
    }

    // Check direct token fields
    if (token == null || token.isEmpty) {
      if (response.containsKey('jwt_token')) {
        token = response['jwt_token'];
      } else if (response.containsKey('token')) {
        token = response['token'];
      } else if (response.containsKey('authToken')) {
        token = response['authToken'];
      } else if (response.containsKey('accessToken')) {
        token = response['accessToken'];
      }
    }

    // Check nested in data object
    if (token == null || token.isEmpty) {
      if (response.containsKey('data') && response['data'] is Map) {
        final data = response['data'] as Map<String, dynamic>;
        if (data.containsKey('jwt_token')) {
          token = data['jwt_token'];
        } else if (data.containsKey('token')) {
          token = data['token'];
        } else if (data.containsKey('authToken')) {
          token = data['authToken'];
        } else if (data.containsKey('accessToken')) {
          token = data['accessToken'];
        }
      }
    }

    return token;
  }

  /// Check if session is valid
  Future<bool> isSessionValid() async {
    try {
      final token = await JwtTokenService.getToken();
      if (token == null || token.isEmpty) {
        return false;
      }

      // Try to validate session with the token
      final response = await ApiController.validateSession();
      return response != null;
    } catch (e) {
      debugPrint('Session validation failed: $e');
      return false;
    }
  }
}
