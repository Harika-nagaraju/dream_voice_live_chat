import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/app_text_button.dart';
import '../../services/new_auth_service.dart';
import '../../services/phone_auth_service.dart';
import '../../services/api_controller.dart';
import 'package:flutter/foundation.dart';
import '../../services/jwt_token_service.dart';
import 'otp_screen.dart';
import '../dashboard/main_tab.dart';

class PasswordLoginScreen extends StatefulWidget {
  final String phoneNumber;
  final VoidCallback? onBack;
  final VoidCallback? onLoginSuccess;

  const PasswordLoginScreen({
    super.key,
    required this.phoneNumber,
    this.onBack,
    this.onLoginSuccess,
  });

  @override
  State<PasswordLoginScreen> createState() => _PasswordLoginScreenState();
}

class _PasswordLoginScreenState extends State<PasswordLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final NewAuthService _authService = NewAuthService();
  final PhoneAuthService _phoneAuthService = PhoneAuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  Future<void> _loginWithPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final password = _passwordController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      // Attempt to login with password using new auth service
      final result = await _authService.loginWithPassword(
        widget.phoneNumber,
        password,
      );

      if (result != null) {
        // Navigate to dashboard after successful login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainTabScreen()),
        );
      } else {
        _showError('Invalid mobile number or password');
      }
    } catch (e) {
      _showError('Login failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _requestOtp() async {
    // If user wants to use OTP instead of password
    setState(() {
      _isLoading = true;
    });

    try {
      await _phoneAuthService.sendOtp(
        phoneNumber: widget.phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('Verification completed automatically');
          await FirebaseAuth.instance.signInWithCredential(credential);
          widget.onLoginSuccess?.call();
        },
        onCodeSent: (String verificationId, int? resendToken) {
          debugPrint(
            'Code sent successfully. Verification ID: $verificationId',
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                phoneNumber: widget.phoneNumber,
                verificationId: verificationId,
              ),
            ),
          ).then((_) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          });
        },
        onVerificationFailed: (FirebaseAuthException e) {
          debugPrint(
            'Verification failed: Code: ${e.code}, Message: ${e.message ?? "no message"}',
          );
          setState(() {
            _isLoading = false;
          });
          _showError('OTP verification failed: ${e.message}');
        },
        onCodeAutoRetrievalTimeout: (String verificationId) {
          debugPrint(
            'Auto retrieval timed out. Verification ID: $verificationId',
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                phoneNumber: widget.phoneNumber,
                verificationId: verificationId,
              ),
            ),
          ).then((_) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          });
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('Failed to send OTP: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _BackButton(
                      onTap: widget.onBack ?? () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 32),

                    Text(
                      'Login with Password',
                      style: FontUtils.titleM(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      "Enter your password for ${widget.phoneNumber}",
                      style: FontUtils.small(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 32),

                    Form(
                      key: _formKey,
                      child: _PasswordField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        onToggleVisibility: _togglePasswordVisibility,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Opacity(
                      opacity: _isLoading ? 0.6 : 1.0,
                      child: IgnorePointer(
                        ignoring: _isLoading,
                        child: AppTextButton(
                          text: 'Login',
                          onPressed: _loginWithPassword,
                          isPrimary: false,
                          backgroundColor: _isLoading
                              ? AppColors.brandBlue.withOpacity(0.5)
                              : AppColors.glassSurfaceStrong,
                          textColor: AppColors.brandBlue,
                          borderRadius: BorderRadius.circular(28),
                          height: 56,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Center(
                      child: TextButton(
                        onPressed: _isLoading ? null : _requestOtp,
                        child: Text(
                          'Use OTP instead',
                          style: FontUtils.buttonLink(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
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
            color: AppColors.glassSurfaceStrong,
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

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggleVisibility;

  const _PasswordField({
    required this.controller,
    required this.obscureText,
    required this.onToggleVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassSurfaceStrong,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: AppColors.stroke, width: 1),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your password';
          }
          if (value.length < 6) {
            return 'Password must be at least 6 characters';
          }
          return null;
        },
        style: FontUtils.input(),
        cursorColor: AppColors.brandBlue,
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.lock_outlined,
            color: AppColors.textSecondary,
            size: 20,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.textSecondary,
              size: 20,
            ),
            onPressed: onToggleVisibility,
          ),
          hintText: 'Enter password',
          hintStyle: FontUtils.inputPlaceholder(),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 0,
          ),
          counterText: '',
          border: InputBorder.none,
        ),
      ),
    );
  }
}
