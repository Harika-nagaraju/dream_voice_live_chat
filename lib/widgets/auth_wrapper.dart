import 'package:flutter/material.dart';
import '../screens/dashboard/main_tab.dart';
import '../screens/auth/enter_mobile_number.dart';
import '../services/new_auth_service.dart';
import '../services/jwt_token_service.dart';

class AuthWrapper extends StatefulWidget {
  final Widget child;

  const AuthWrapper({super.key, required this.child});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final NewAuthService _authService = NewAuthService();
  bool _isCheckingAuth = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  void _checkAuthStatus() async {
    try {
      final hasToken = await JwtTokenService.hasToken();
      bool isAuthenticated = false;

      if (hasToken) {
        // Validate the session
        isAuthenticated = await _authService.isSessionValid();
      }

      if (mounted) {
        setState(() {
          _isCheckingAuth = false;
          _isAuthenticated = isAuthenticated;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingAuth = false;
          _isAuthenticated = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      // Show the child widget (loading state) while checking auth
      return widget.child;
    }

    // If authenticated, show the main content
    // Otherwise, redirect to login
    return _isAuthenticated
        ? const MainTabScreen()
        : const EnterMobileNumberScreen();
  }
}
