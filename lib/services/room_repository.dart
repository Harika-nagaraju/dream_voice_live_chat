import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/room_model.dart';
import '../services/api_service.dart';
import '../services/api_endpoint.dart';
import '../services/jwt_token_service.dart';

class RoomRepository {
  /// Create a new room with proper authorization
  static Future<CreateRoomResponse?> createRoom({
    required String name,
    required String type,
    required String category,
    required bool isPublic,
    required String language,
    required int maxParticipants,
    required String password,
  }) async {
    try {
      // Get the stored JWT token
      String? token = await JwtTokenService.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('Session expired. Please login again.');
        return null;
      }

      debugPrint('Creating room with token: ${token.substring(0, 10)}...');

      // Prepare the request body
      final requestBody = CreateRoomRequest(
        name: name,
        type: type,
        category: category,
        isPublic: isPublic,
        language: language,
        maxParticipants: maxParticipants,
        password: password,
      ).toJson();

      // Get headers with authorization
      final headers = await ApiService.getAuthHeaders();

      // Make the API call with the authorization header
      final response = await ApiService.post(
        ApiEndpoint.createRoom,
        body: requestBody,
        headers: headers,
      );

      debugPrint('Create room API response: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      // Handle 401 unauthorized - clear token and redirect to login
      if (response.statusCode == 401) {
        debugPrint(
          '401 Unauthorized - clearing token and redirecting to login',
        );
        await JwtTokenService.clearToken();
        return null;
      }

      // Check if response is successful
      if (ApiService.isSuccessful(response.statusCode)) {
        final result = ApiService.parseJsonResponse(response.body);

        if (result != null) {
          return CreateRoomResponse.fromJson(result);
        } else {
          debugPrint('Failed to parse create room response JSON');
          return null;
        }
      } else {
        debugPrint(
          'Create room API failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } on SocketException {
      debugPrint('Network error while creating room');
      return null;
    } catch (e) {
      debugPrint('Error creating room: $e');
      return null;
    }
  }

  /// Join an existing room with proper authorization
  static Future<JoinRoomResponse?> joinRoom({required String roomId}) async {
    try {
      // Get the stored JWT token
      String? token = await JwtTokenService.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('Session expired. Please login again.');
        return null;
      }

      debugPrint(
        'Joining room $roomId with token: ${token.substring(0, 10)}...',
      );

      // Prepare the request body
      final requestBody = {"roomId": roomId};

      // Get headers with authorization
      final headers = await ApiService.getAuthHeaders();

      // Make the API call with the authorization header
      final response = await ApiService.post(
        ApiEndpoint.joinRoom,
        body: requestBody,
        headers: headers,
      );

      debugPrint('Join room API response: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      // Handle 401 unauthorized - clear token and redirect to login
      if (response.statusCode == 401) {
        debugPrint(
          '401 Unauthorized - clearing token and redirecting to login',
        );
        await JwtTokenService.clearToken();
        return null;
      }

      // Check if response is successful
      if (ApiService.isSuccessful(response.statusCode)) {
        final result = ApiService.parseJsonResponse(response.body);

        if (result != null) {
          return JoinRoomResponse.fromJson(result);
        } else {
          debugPrint('Failed to parse join room response JSON');
          return null;
        }
      } else {
        debugPrint(
          'Join room API failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } on SocketException {
      debugPrint('Network error while joining room');
      return null;
    } catch (e) {
      debugPrint('Error joining room: $e');
      return null;
    }
  }
}
