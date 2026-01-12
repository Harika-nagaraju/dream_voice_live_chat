import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import 'otp_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';
import '../../services/new_auth_service.dart';
import '../../services/jwt_token_service.dart';

enum AuthMode { newUser, existingUser }

class EnterMobileNumberScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const EnterMobileNumberScreen({super.key, this.onBack});

  @override
  State<EnterMobileNumberScreen> createState() =>
      _EnterMobileNumberScreenState();
}

class _EnterMobileNumberScreenState extends State<EnterMobileNumberScreen> {
  String _selectedCountryCode = '+91';
  final List<String> _countryCodes = ['+91', '+1', '+44', '+61', '+49', '+33'];
  // Controllers
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // State variables
  bool _obscurePassword = true;
  bool _isLoading = false;
  AuthMode? _authMode;

  @override
  void initState() {
    super.initState();
    _checkExistingUserStatus();
  }

  Future<void> _checkExistingUserStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool isExistingUser = prefs.getBool('is_existing_user') ?? false;

    setState(() {
      _authMode = isExistingUser
          ? AuthMode.existingUser
          : null; // null means new user initially
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Toggle between new user and existing user modes
  void _toggleAuthMode(AuthMode mode) {
    setState(() {
      _authMode = mode;
    });
  }

  Future<void> _handleSendOtp() async {
    final phoneNumber = _selectedCountryCode + _mobileController.text.trim();

    // Extract just the mobile number part (without country code) for validation
    String mobileNumberPart = phoneNumber.substring(
      _selectedCountryCode.length,
    );
    if (mobileNumberPart.length < 10) {
      _showErrorDialog('Please enter a valid mobile number');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = NewAuthService();
      await authService.registerOrLoginWithOtp(
        phoneNumber,
        onCodeSent: (String verificationId, int? resendToken) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                phoneNumber: phoneNumber,
                isNewUser: true,
                onBack: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/welcome',
                    (route) => false,
                  );
                },
              ),
            ),
          );
        },
        onVerificationFailed: (FirebaseAuthException error) {
          _showErrorDialog('Failed to send OTP: ${error.message}');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Optionally handle timeout
        },
        verificationCompleted: (PhoneAuthCredential credential) {
          // Optionally handle auto verification
        },
      );
    } catch (e) {
      _showErrorDialog('Failed to send OTP: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogin() async {
    final phoneNumber = _selectedCountryCode + _mobileController.text.trim();
    final password = _passwordController.text;

    // Extract just the mobile number part (without country code) for validation
    String mobileNumberPart = phoneNumber.substring(
      _selectedCountryCode.length,
    );
    if (mobileNumberPart.length < 10) {
      _showErrorDialog('Please enter a valid mobile number');
      return;
    }

    if (password.isEmpty) {
      _showErrorDialog('Please enter your password');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = NewAuthService();
      final response = await authService.loginWithPassword(
        phoneNumber,
        password,
      );

      if (response != null && response['status'] == 200) {
        // Successful login - store user info and navigate to dashboard
        // Extract and store JWT token
        String? token;
        if (response['recordList'] != null &&
            response['recordList'].length > 0) {
          token = response['recordList'][0]['token'] as String?;
        }
        if (token != null && token.isNotEmpty) {
          await JwtTokenService.setToken(token);
        }

        // Navigate directly to dashboard
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        // Show backend error message without retrying
        String errorMessage = response?['message'] ?? 'Login failed';
        _showErrorDialog(errorMessage);
      }
    } catch (e) {
      _showErrorDialog('Login failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: FontUtils.small(color: AppColors.textSecondary)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F6FF), // Lavender white
              Color(0xFFFBE7FF), // Soft pink
              Color(0xFFE9F5FF), // Light blue
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                _BackButton(
                  onTap:
                      widget.onBack ??
                      () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/welcome',
                          (route) => false,
                        );
                      },
                ),
                const SizedBox(height: 40),
                // App Logo
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF7AD9), Color(0xFF9B5BFF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/dream_voice_logo.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Enter Mobile Number',
                  style: FontUtils.titleL(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                Text(
                  'Enter your mobile number to continue',
                  style: FontUtils.small(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                /// COUNTRY CODE + MOBILE NUMBER
                _label('Mobile Number'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCountryCode,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down),
                              style: FontUtils.input(
                                color: AppColors.textPrimary,
                              ),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedCountryCode = newValue!;
                                });
                              },
                              items: _countryCodes
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TextField(
                            controller: _mobileController,
                            keyboardType: TextInputType.phone,
                            style: FontUtils.input(
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Enter mobile number',
                              hintStyle: FontUtils.inputPlaceholder(
                                color: AppColors.textSecondary,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Password field - visible only for existing users
                if (_authMode == AuthMode.existingUser) ...[
                  _label('Password'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: FontUtils.input(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Enter password',
                                hintStyle: FontUtils.inputPlaceholder(
                                  color: AppColors.textSecondary,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 16,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        // Navigate to forgot password flow
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ForgotPasswordScreen(
                              onBack: () {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/welcome',
                                  (route) => false,
                                );
                              },
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: FontUtils.small(color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                const SizedBox(height: 20),

                /// ACTION BUTTON (Send OTP or Login)
                const SizedBox(height: 20),
                Container(
                  height: 56,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF7AD9), Color(0xFF9B5BFF)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF9B5BFF).withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _isLoading
                      ? Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.white,
                              ),
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: _authMode == AuthMode.existingUser
                              ? _handleLogin
                              : _handleSendOtp,
                          child: Center(
                            child: Text(
                              _authMode == AuthMode.existingUser
                                  ? 'Login'
                                  : 'Send OTP',
                              style: FontUtils.medium(
                                size: 16,
                                color: AppColors.white,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                ),

                // Conditional UI based on auth mode
                if (_authMode == null) ...[
                  // When mode is not determined, show options to select user type
                  const SizedBox(height: 16),
                  // New User Button - Navigate to Signup Screen
                  Container(
                    height: 56,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF7AD9), Color(0xFF9B5BFF)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF9B5BFF).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: () {
                        // Navigate to signup screen with mobile number
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupScreen(
                              mobileNumber: _mobileController.text.isNotEmpty
                                  ? _mobileController.text.trim()
                                  : null,
                            ),
                          ),
                        );
                      },
                      child: Center(
                        child: Text(
                          'New User - Sign Up',
                          style: FontUtils.medium(
                            size: 16,
                            color: AppColors.white,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Existing User Button
                  Container(
                    height: 56,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppColors.stroke),
                    ),
                    child: GestureDetector(
                      onTap: () => _toggleAuthMode(AuthMode.existingUser),
                      child: Center(
                        child: Text(
                          'Existing User - Login',
                          style: FontUtils.medium(
                            size: 16,
                            color: AppColors.brandPurple,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: AppColors.stroke, width: 1),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
