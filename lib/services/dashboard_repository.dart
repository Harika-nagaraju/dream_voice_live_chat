import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dashboard_models.dart';
import '../services/api_service.dart';
import '../services/api_endpoint.dart';
import '../services/jwt_token_service.dart';
import '../services/api_controller.dart';

class DashboardRepository {
  /// Fetch dashboard home data with proper authorization
  static Future<DashboardResponse?> fetchDashboardHome() async {
    try {
      // Get the stored JWT token
      String? token = await JwtTokenService.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('Session expired. Please login again.');
        return null;
      }

      debugPrint(
        'Fetching dashboard data with token: ${token.substring(0, 10)}...',
      );

      // Make the API call with the authorization header
      final response = await ApiService.get(
        ApiEndpoint.dashboardHome,
        headers: {'Authorization': 'Bearer $token'},
      );

      debugPrint('Dashboard API response: ${response.statusCode}');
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
          final dashboardResponse = DashboardResponse.fromJson(result);

          // Store the token if it was updated in the response
          if (dashboardResponse.token.isNotEmpty) {
            await JwtTokenService.setToken(dashboardResponse.token);
            debugPrint('New JWT token stored from dashboard response');
          }

          return dashboardResponse;
        } else {
          debugPrint('Failed to parse dashboard response JSON');
          return null;
        }
      } else {
        debugPrint(
          'Dashboard API failed: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } on SocketException {
      debugPrint('Network error while fetching dashboard data');
      return null;
    } catch (e) {
      debugPrint('Error fetching dashboard data: $e');
      return null;
    }
  }
}
