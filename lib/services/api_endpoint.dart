class ApiEndpoint {
  // Base URL - replace with your actual API base URL
  static const String baseUrl = 'http://194.61.31.96:5000'; // Example URL

  // Authentication endpoints
  static const String login = '/app/auth/login';
  static const String register = '/app/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String verifyEmail = '/auth/verify-email';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String setPassword = '/auth/set-password';
  static const String validateSession = '/app/auth/validate-session';
  static const String dashboardHome = '/app/dashboard/home';

  // User endpoints
  static const String userProfile = '/user/profile';
  static const String updateUserProfile = '/user/profile';
  static const String changePassword = '/user/change-password';
  static const String deleteUser = '/user/delete';

  // Room endpoints
  static const String createRoom = '/app/room/create';
  static const String joinRoom = '/app/room/join';
  static const String leaveRoom = '/rooms/leave';
  static const String getRooms = '/rooms';
  static const String getRoomDetails = '/rooms/';
  static const String endRoom = '/rooms/end';

  // Chat endpoints
  static const String sendMessage = '/chat/send';
  static const String getMessages = '/chat/messages/';
  static const String getChatHistory = '/chat/history';

  // Gift endpoints
  static const String getGifts = '/gifts';
  static const String sendGift = '/gifts/send';
  static const String getGiftHistory = '/gifts/history';

  // Wallet endpoints
  static const String getWallet = '/wallet';
  static const String addBalance = '/wallet/add';
  static const String withdraw = '/wallet/withdraw';
  static const String transactionHistory = '/wallet/transactions';

  // Social endpoints
  static const String followUser = '/social/follow';
  static const String unfollowUser = '/social/unfollow';
  static const String getFollowers = '/social/followers';
  static const String getFollowing = '/social/following';
  static const String getUserProfile = '/social/profile/';

  // Notification endpoints
  static const String getNotifications = '/notifications';
  static const String markAsRead = '/notifications/read';
  static const String markAllAsRead = '/notifications/read-all';

  // File upload endpoints
  static const String uploadImage = '/upload/image';
  static const String uploadVideo = '/upload/video';
}
