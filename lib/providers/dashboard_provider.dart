import 'package:flutter/foundation.dart';
import '../models/dashboard_models.dart';
import '../models/room_model.dart';
import '../services/dashboard_repository.dart';
import '../services/jwt_token_service.dart';
import '../services/room_repository.dart';

class DashboardProvider with ChangeNotifier {
  DashboardResponse? _dashboardData;
  bool _isLoading = false;
  String _errorMessage = '';

  DashboardResponse? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Fetch dashboard home data
  Future<void> fetchDashboardHome() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Check if we have a token before attempting to fetch dashboard data
      String? token = await _getToken();
      if (token == null || token.isEmpty) {
        // Global auth guard: abort API call if no token
        debugPrint('Session expired. Please login again.');
        _errorMessage = 'Session expired. Please login again.';
        _dashboardData = null;
        return; // Don't continue with API call
      } else {
        final result = await DashboardRepository.fetchDashboardHome();

        if (result != null) {
          _dashboardData = result;
          _errorMessage = '';
        } else {
          _errorMessage = 'Failed to load dashboard data';
        }
      }
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      debugPrint('Error in DashboardProvider: \$e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Helper method to get token
  Future<String?> _getToken() async {
    try {
      return await JwtTokenService.getToken();
    } catch (e) {
      debugPrint('Error getting token: \$e');
      return null;
    }
  }

  /// Get top rankers from dashboard data
  List<TopRanker> get topRankers {
    if (_dashboardData != null && _dashboardData!.recordList.isNotEmpty) {
      return _dashboardData!.recordList[0].topRankers;
    }
    return [];
  }

  /// Get trending audio rooms from dashboard data
  List<TrendingAudio> get trendingAudio {
    if (_dashboardData != null && _dashboardData!.recordList.isNotEmpty) {
      return _dashboardData!.recordList[0].trendingAudio;
    }
    return [];
  }

  /// Get trending video from dashboard data (can be empty)
  List<dynamic> get trendingVideo {
    if (_dashboardData != null && _dashboardData!.recordList.isNotEmpty) {
      return _dashboardData!.recordList[0].trendingVideo;
    }
    return [];
  }

  /// Join a specific room by ID
  Future<JoinRoomResponse?> joinRoom({required String roomId}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Check if we have a token before attempting to join room
      String? token = await _getToken();
      if (token == null || token.isEmpty) {
        _errorMessage = 'Session expired. Please login again.';
        return null;
      } else {
        final result = await RoomRepository.joinRoom(roomId: roomId);
        if (result != null) {
          _errorMessage = '';
          return result;
        } else {
          _errorMessage = 'Failed to join room';
        }
      }
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      debugPrint('Error joining room: \$e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }
}
