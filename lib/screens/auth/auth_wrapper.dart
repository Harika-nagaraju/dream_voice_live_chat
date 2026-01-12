import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../dashboard/main_tab.dart';
import '../profile/profile_setup_screen.dart';
import 'enter_mobile_number.dart';
import 'password_login_screen.dart';
import '../../services/auth_service.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool? _isProfileCompleted;
  bool _isCheckingProfile = true;

  @override
  void initState() {
    super.initState();
    _checkProfileStatus();
  }

  Future<void> _checkProfileStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isProfileCompleted = prefs.getBool('isProfileCompleted') ?? false;
      _isCheckingProfile = false;
    });
  }

  void _onProfileCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isProfileCompleted', true);
    setState(() {
      _isProfileCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting ||
            _isCheckingProfile) {
          // Show a loading indicator while checking auth state
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Check if user is logged in
        if (snapshot.hasData && snapshot.data != null) {
          // User is logged in, check if profile is completed
          if (_isProfileCompleted == true) {
            // Profile is completed, navigate to home screen
            return const MainTabScreen();
          } else {
            // Profile not completed, show profile setup screen
            return ProfileSetupScreen(
              onBack: () async {
                // Sign out and go back to login
                await FirebaseAuth.instance.signOut();
              },
              onProfileCompleted: _onProfileCompleted,
            );
          }
        } else {
          // User is not logged in, navigate to login screen
          return const EnterMobileNumberScreen();
        }
      },
    );
  }
}
