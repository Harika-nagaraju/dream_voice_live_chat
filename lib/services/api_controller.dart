import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/dashboard_models.dart';
import '../services/api_service.dart';
import '../services/api_endpoint.dart';
import '../services/jwt_token_service.dart';
import '../models/dashboard_models.dart';
import '../services/dashboard_repository.dart';

class ApiController {
  // Authentication methods
  /// Login with mobile only (no password)
  static Future<Map<String, dynamic>?> login(String mobile) async {
    try {
      debugPrint('Attempting login with mobile: $mobile');
      final response = await ApiService.post(
        ApiEndpoint.login,
        body: {'mobile': mobile},
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      debugPrint('Login response status: ${response.statusCode}');
      debugPrint('Login response headers: ${response.headers}');
      debugPrint('Login response body: ${response.body}');

      // First check HTTP status code
      if (!ApiService.isSuccessful(response.statusCode)) {
        debugPrint('Login failed with status: ${response.statusCode}');

        // Check if response is HTML (500 error page) instead of JSON
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          debugPrint(
            'HTML Error Content: ${response.body.substring(0, response.body.length < 500 ? response.body.length : 500)}',
          );
          throw Exception('Server error - please try again later');
        } else {
          debugPrint('Response body: ${response.body}');

          // Try to parse error response as JSON to get specific error message
          try {
            final errorResult = ApiService.parseJsonResponse(response.body);
            if (response.statusCode >= 500) {
              // For server errors (500+), don't provide specific error details to prevent retries
              throw Exception('Server error - please try again later');
            } else if (errorResult != null &&
                errorResult.containsKey('message')) {
              throw Exception('Login failed: ${errorResult['message']}');
            } else if (errorResult != null &&
                errorResult.containsKey('error')) {
              throw Exception('Login failed: ${errorResult['error']}');
            }
          } catch (parseError) {
            debugPrint('Could not parse error response as JSON: $parseError');
            if (response.statusCode >= 500) {
              throw Exception('Server error - please try again later');
            }
          }

          throw Exception('Login failed with status: ${response.statusCode}');
        }

        return null;
      }

      // Only parse JSON if content-type indicates JSON response
      String contentType = response.headers['content-type'] ?? '';
      if (!contentType.contains('application/json')) {
        debugPrint(
          'Warning: Expected JSON response but got content-type: $contentType',
        );

        // Check if it's HTML response (500 error page)
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          throw Exception('Server error - please try again later');
        }
      }

      final result = ApiService.parseJsonResponse(response.body);
      debugPrint('Login API response: ${response.body}');
      debugPrint('Parsed result: $result');

      if (result == null) {
        debugPrint('Failed to parse login response as JSON');
        throw Exception('Invalid response format from server');
      }

      // Extract and store JWT token from the correct location in the response
      String? token;

      // First try to get token from recordList[0].token (as per API spec)
      if (result['recordList'] != null && result['recordList'].length > 0) {
        token = result['recordList'][0]['token'] as String?;
      }

      // If not found in recordList, try to get token from root level
      if (token == null || token.isEmpty) {
        token = result['token'] as String?;
      }

      // Check common token field names
      if (token == null || token.isEmpty) {
        token = result['authToken'] as String?;
      }
      if (token == null || token.isEmpty) {
        token = result['accessToken'] as String?;
      }
      if (token == null || token.isEmpty) {
        token = result['data']?['token'] as String?;
      }
      if (token == null || token.isEmpty) {
        token = result['data']?['authToken'] as String?;
      }
      if (token == null || token.isEmpty) {
        token = result['data']?['accessToken'] as String?;
      }

      if (token != null && token.isNotEmpty) {
        await JwtTokenService.setToken(token);
        debugPrint('JWT token stored successfully after login');
      } else {
        debugPrint(
          'No token found in login response - treating as failed login',
        );
        debugPrint('Available keys in response: ${result.keys.toList()}');
        return null; // Treat missing token as failed login
      }

      // Return the full response which may contain the JWT token
      return result;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow; // Rethrow the exception so the calling code can handle it
    }
  }

  static Future<Map<String, dynamic>?> register(
    String mobileNumber,
    String password,
    String name,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.register,
        body: {
          'mobileNumber': mobileNumber,
          'password': password,
          'name': name,
        },
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Registration failed: ${response.statusCode} - ${response.body}',
        );

        // Check if response is HTML (500 error page) instead of JSON
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          throw Exception('Server error - please try again later');
        }

        // Parse error response to get specific error message
        try {
          final errorResult = ApiService.parseJsonResponse(response.body);
          if (errorResult != null && errorResult.containsKey('message')) {
            throw Exception('Registration failed: ${errorResult['message']}');
          } else if (errorResult != null && errorResult.containsKey('error')) {
            throw Exception('Registration failed: ${errorResult['error']}');
          }
        } catch (parseError) {
          debugPrint('Could not parse error response as JSON: $parseError');
        }

        throw Exception(
          'Registration failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Registration error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> registerCompleteProfile({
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
      // Prepare the request body with conditional email field
      final body = {
        'uid': uid,
        'name': name,
        'username': username,
        'mobile': mobile,
        'gender': gender,
        'dob': dob,
        'country': country,
        'bio': bio ?? 'Hey there! I am new here.',
        'fcmToken': fcmToken,
      };

      // Add email field only if it has a value, otherwise add as empty string
      if (email.isNotEmpty) {
        body['email'] = email;
      } else {
        body['email'] = '';
      }

      debugPrint('Register API payload: ' + body.toString());

      final response = await ApiService.post(ApiEndpoint.register, body: body);
      debugPrint(
        'Register API response: ${response.statusCode} - ${response.body}',
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        final result = ApiService.parseJsonResponse(response.body);
        debugPrint(
          'Complete profile registration API response: \${response.body}',
        );
        debugPrint('Parsed result: \$result');

        // Extract and store JWT token from the correct location in the response
        String? token;

        // First try to get token from recordList[0].token (as per API spec)
        if (result != null &&
            result['recordList'] != null &&
            result['recordList'].length > 0) {
          token = result['recordList'][0]['token'] as String?;
        }

        // If not found in recordList, try to get token from root level
        if (token == null || token.isEmpty) {
          token = result?['token'] as String?;
        }

        // Check common token field names
        if (token == null || token.isEmpty) {
          token = result?['authToken'] as String?;
        }
        if (token == null || token.isEmpty) {
          token = result?['accessToken'] as String?;
        }
        if (token == null || token.isEmpty) {
          token = result?['data']?['token'] as String?;
        }
        if (token == null || token.isEmpty) {
          token = result?['data']?['authToken'] as String?;
        }
        if (token == null || token.isEmpty) {
          token = result?['data']?['accessToken'] as String?;
        }

        if (token != null && token.isNotEmpty) {
          await JwtTokenService.setToken(token);
          debugPrint('JWT token stored successfully after registration');
        } else {
          debugPrint('No token found in registration response');
        }

        // Return the full response which may contain the JWT token
        return result;
      } else {
        debugPrint(
          'Complete profile registration failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Complete profile registration error: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> forgotPassword(String email) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.forgotPassword,
        body: {'email': email},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Forgot password failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Forgot password error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.resetPassword,
        body: {'email': email, 'otp': otp, 'newPassword': newPassword},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Reset password failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Reset password error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> verifyOtp(
    String mobileNumber,
    String otp,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.verifyOtp,
        body: {'mobileNumber': mobileNumber, 'otp': otp},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'OTP verification failed: ${response.statusCode} - ${response.body}',
        );

        // Check if response is HTML (500 error page) instead of JSON
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          throw Exception('Server error - please try again later');
        }

        // Parse error response to get specific error message
        try {
          final errorResult = ApiService.parseJsonResponse(response.body);
          if (errorResult != null && errorResult.containsKey('message')) {
            throw Exception(
              'OTP verification failed: ${errorResult['message']}',
            );
          } else if (errorResult != null && errorResult.containsKey('error')) {
            throw Exception('OTP verification failed: ${errorResult['error']}');
          }
        } catch (parseError) {
          debugPrint('Could not parse error response as JSON: $parseError');
        }

        throw Exception(
          'OTP verification failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('OTP verification error: $e');
      rethrow; // Rethrow the exception so the calling code can handle it
    }
  }

  static Future<Map<String, dynamic>?> sendOtp(String mobileNumber) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.sendOtp,
        body: {'mobileNumber': mobileNumber},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Send OTP failed: ${response.statusCode} - ${response.body}',
        );

        // Handle 404 - endpoint doesn't exist
        if (response.statusCode == 404) {
          debugPrint('Send OTP endpoint does not exist');
          throw Exception('Send OTP endpoint not found');
        }

        // Check if response is HTML (500 error page) instead of JSON
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          throw Exception('Server error - please try again later');
        }

        // Parse error response to get specific error message
        try {
          final errorResult = ApiService.parseJsonResponse(response.body);
          if (errorResult != null && errorResult.containsKey('message')) {
            throw Exception('Send OTP failed: ${errorResult['message']}');
          } else if (errorResult != null && errorResult.containsKey('error')) {
            throw Exception('Send OTP failed: ${errorResult['error']}');
          }
        } catch (parseError) {
          debugPrint('Could not parse error response as JSON: $parseError');
        }

        throw Exception('Send OTP failed with status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Send OTP error: $e');
      rethrow; // Rethrow the exception so the calling code can handle it
    }
  }

  static Future<Map<String, dynamic>?> resendOtp(String mobileNumber) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.resendOtp,
        body: {'mobileNumber': mobileNumber},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Resend OTP failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Resend OTP error: $e');
      return null;
    }
  }

  // User profile methods
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await ApiService.get(
        '${ApiEndpoint.userProfile}/$userId',
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Get user profile failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Get user profile error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> updateUserProfile(
    String userId, {
    String? name,
    String? email,
    String? bio,
    String? avatar,
  }) async {
    try {
      final response = await ApiService.put(
        ApiEndpoint.updateUserProfile,
        body: {
          'userId': userId,
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (bio != null) 'bio': bio,
          if (avatar != null) 'avatar': avatar,
        },
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Update user profile failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Update user profile error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> setPassword(
    String password,
    String token,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.setPassword,
        body: {'password': password},
        headers: {'Authorization': 'Bearer $token'},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Set password failed: ${response.statusCode} - ${response.body}',
        );

        // Check if response is HTML (500 error page) instead of JSON
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          throw Exception('Server error - please try again later');
        }

        // Parse error response to get specific error message
        try {
          final errorResult = ApiService.parseJsonResponse(response.body);
          if (errorResult != null && errorResult.containsKey('message')) {
            throw Exception('Set password failed: ${errorResult['message']}');
          } else if (errorResult != null && errorResult.containsKey('error')) {
            throw Exception('Set password failed: ${errorResult['error']}');
          }
        } catch (parseError) {
          debugPrint('Could not parse error response as JSON: $parseError');
        }

        throw Exception(
          'Set password failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Set password error: $e');
      rethrow; // Rethrow the exception so the calling code can handle it
    }
  }

  static Future<Map<String, dynamic>?> changePassword(
    String userId,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.changePassword,
        body: {
          'userId': userId,
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Change password failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Change password error: $e');
      return null;
    }
  }

  // Room methods
  static Future<Map<String, dynamic>?> createRoom({
    required String hostId,
    required String roomName,
    String? description,
    bool isPrivate = false,
  }) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.createRoom,
        body: {
          'hostId': hostId,
          'roomName': roomName,
          if (description != null) 'description': description,
          'isPrivate': isPrivate,
        },
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Create room failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Create room error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getRooms() async {
    try {
      final response = await ApiService.get(ApiEndpoint.getRooms);

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Get rooms failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Get rooms error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> joinRoom(
    String roomId,
    String userId,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.joinRoom,
        body: {'roomId': roomId, 'userId': userId},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Join room failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Join room error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> leaveRoom(
    String roomId,
    String userId,
  ) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.leaveRoom,
        body: {'roomId': roomId, 'userId': userId},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Leave room failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Leave room error: $e');
      return null;
    }
  }

  // Chat methods
  static Future<Map<String, dynamic>?> sendMessage({
    required String roomId,
    required String senderId,
    required String message,
  }) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.sendMessage,
        body: {'roomId': roomId, 'senderId': senderId, 'message': message},
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Send message failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Send message error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getMessages(String roomId) async {
    try {
      final response = await ApiService.get(
        '${ApiEndpoint.getMessages}$roomId',
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Get messages failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Get messages error: $e');
      return null;
    }
  }

  // Gift methods
  static Future<Map<String, dynamic>?> getGifts() async {
    try {
      final response = await ApiService.get(ApiEndpoint.getGifts);

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Get gifts failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Get gifts error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> sendGift({
    required String senderId,
    required String receiverId,
    required String giftId,
    required String roomId,
  }) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.sendGift,
        body: {
          'senderId': senderId,
          'receiverId': receiverId,
          'giftId': giftId,
          'roomId': roomId,
        },
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Send gift failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Send gift error: $e');
      return null;
    }
  }

  // Wallet methods
  static Future<Map<String, dynamic>?> getWallet(String userId) async {
    try {
      final response = await ApiService.get('${ApiEndpoint.getWallet}/$userId');

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Get wallet failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Get wallet error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> addBalance({
    required String userId,
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      final response = await ApiService.post(
        ApiEndpoint.addBalance,
        body: {
          'userId': userId,
          'amount': amount,
          'paymentMethod': paymentMethod,
        },
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Add balance failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Add balance error: $e');
      return null;
    }
  }

  // File upload methods
  static Future<Map<String, dynamic>?> uploadImage(File imageFile) async {
    try {
      final response = await ApiService.uploadFile(
        ApiEndpoint.uploadImage,
        imageFile,
        'image',
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Upload image failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Upload image error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> uploadVideo(File videoFile) async {
    try {
      final response = await ApiService.uploadFile(
        ApiEndpoint.uploadVideo,
        videoFile,
        'video',
      );

      if (ApiService.isSuccessful(response.statusCode)) {
        return ApiService.parseJsonResponse(response.body);
      } else {
        debugPrint(
          'Upload video failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Upload video error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> validateSession() async {
    try {
      // Get the stored JWT token
      String? token = await JwtTokenService.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('No JWT token found for session validation');
        return null;
      }

      debugPrint('Validating session with token: ${token.substring(0, 10)}...');

      // Make the API call with the authorization header
      final response = await ApiService.get(
        ApiEndpoint.validateSession,
        headers: {'Authorization': 'Bearer $token'},
      );

      debugPrint('Session validation response: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (ApiService.isSuccessful(response.statusCode)) {
        final result = ApiService.parseJsonResponse(response.body);
        debugPrint('Session validation API response: ${response.body}');
        debugPrint('Parsed result: $result');
        if (result != null) {
          debugPrint('Session validation successful: ${result['message']}');

          // If validation is successful, save the user data
          if (result['recordList'] != null && result['recordList'].length > 0) {
            await JwtTokenService.setUserData(result['recordList'][0]);
            debugPrint('User data stored from session validation');
          }

          // Store the token if it was updated in the response
          if (result['token'] != null && result['token'].isNotEmpty) {
            await JwtTokenService.setToken(result['token']);
            debugPrint('New JWT token stored from session validation response');
          }
        }
        return result;
      } else {
        debugPrint(
          'Session validation failed: ${response.statusCode} - ${response.body}',
        );

        // Check if response is HTML (500 error page) instead of JSON
        if (response.body.startsWith('<!DOCTYPE html>') ||
            response.body.contains('<html') ||
            response.body.contains('<body') ||
            response.body.contains('<title')) {
          debugPrint('Received HTML error page instead of JSON');
          // Clear the token if validation fails
          await JwtTokenService.clearToken();
          throw Exception('Server error - please try again later');
        }

        // Parse error response to get specific error message
        try {
          final errorResult = ApiService.parseJsonResponse(response.body);
          if (errorResult != null && errorResult.containsKey('message')) {
            debugPrint('Session validation failed: ${errorResult['message']}');
          } else if (errorResult != null && errorResult.containsKey('error')) {
            debugPrint('Session validation failed: ${errorResult['error']}');
          }
        } catch (parseError) {
          debugPrint('Could not parse error response as JSON: $parseError');
        }

        // Clear the token if validation fails
        await JwtTokenService.clearToken();
        return null;
      }
    } catch (e) {
      debugPrint('Session validation error: $e');
      // Clear the token if there's an error
      await JwtTokenService.clearToken();
      return null;
    }
  }

  // Dashboard methods
  static Future<DashboardResponse?> fetchDashboardHome() async {
    try {
      final result = await DashboardRepository.fetchDashboardHome();

      // If the repository updated the token, we don't need to do anything additional here
      // as the repository already handles token storage
      return result;
    } catch (e) {
      debugPrint('Dashboard API error: $e');
      return null;
    }
  }
}
