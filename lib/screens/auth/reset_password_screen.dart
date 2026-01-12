import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

// import '../../services/phone_auth_service.dart'; // Not needed for email-based reset
import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/app_text_button.dart';
import 'enter_mobile_number.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  static const int _otpLength = 6;
  static const int _initialSeconds = 90;

  late final List<TextEditingController> _otpControllers;
  late final List<FocusNode> _otpFocusNodes;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _error;
  String? _verificationId;
  int _secondsLeft = _initialSeconds;
  Timer? _timer;

  final AuthService _authService = AuthService();

  /// Verify email OTP and reset password
  Future<void> _verifyEmailOtpAndResetPassword(String newPassword) async {
    // In a real implementation, you would call a backend API to verify the OTP
    // and reset the password

    // Example API call:
    // final response = await http.post(
    //   Uri.parse('https://your-backend.com/api/verify-email-otp'),
    //   body: {
    //     'email': widget.email,
    //     'otp': _otpCode,
    //     'newPassword': newPassword,
    //   },
    // );

    // For simulation, we'll just assume the OTP is valid if it's 6 digits
    // In a real implementation, you would validate with your backend
    if (_otpCode.length != 6) {
      throw Exception('Invalid OTP');
    }

    // Update password in Firebase Auth
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    }

    // Reset OTP attempts after successful verification
    await _authService.resetOtpAttempts(widget.email);
  }

  @override
  void initState() {
    super.initState();
    _otpControllers = List.generate(_otpLength, (_) => TextEditingController());
    _otpFocusNodes = List.generate(_otpLength, (_) => FocusNode());
    _startTimer();
    _sendOtp();
  }

  @override
  void dispose() {
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _secondsLeft = _initialSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _sendOtp() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _authService.checkAndIncrementOtpAttempts(widget.email);

      // In a real implementation, you would send an email OTP to the user
      // This would typically involve calling a backend service
      // For now, we'll just start the timer and let the user enter OTP

      // This screen is for password reset after the user has clicked a reset link
      // and needs to enter the OTP sent to their email and set a new password

      // Since this is a simulation, we'll just start the timer
      setState(() {
        _isLoading = false;
      });

      // In a real implementation, you would call an API to send the OTP to the email
      // await _sendEmailOtp(widget.email);
    } catch (_) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to send OTP. Please try again.';
      });
    }
  }

  String get _otpCode => _otpControllers.map((c) => c.text).join();

  bool get _isOtpComplete =>
      _otpCode.length == _otpLength && !_otpCode.contains(RegExp(r'[^0-9]'));

  void _onOtpChanged(int index, String value) {
    if (value.length > 1) {
      _otpControllers[index].text = value[value.length - 1];
      _otpControllers[index].selection = const TextSelection.collapsed(
        offset: 1,
      );
    }
    if (value.isNotEmpty && index < _otpLength - 1) {
      _otpFocusNodes[index + 1].requestFocus();
    }
    setState(() {});
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool _isValidPassword(String password) => password.length >= 6;

  Future<void> _handleResetPassword() async {
    if (_isLoading) return;

    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (!_isOtpComplete) {
      setState(() => _error = 'Please enter the complete OTP');
      return;
    }

    if (!_isValidPassword(newPassword)) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() => _error = 'Passwords do not match');
      return;
    }

    // For email OTP, we don't use verificationId like with phone auth
    // We just verify the entered OTP against the expected one

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // For email-based password reset, we need to verify the OTP and then update the password
      // This would typically involve calling a backend API to verify the OTP
      await _verifyEmailOtpAndResetPassword(newPassword);

      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset successfully'),
          backgroundColor: AppColors.success,
        ),
      );

      /// ✅ ALWAYS GO TO LOGIN SCREEN
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const EnterMobileNumberScreen()),
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Failed to reset password. Please try again.';
        });
      }
    }
  }

  void _handleResend() async {
    if (_secondsLeft > 0) return;

    for (final c in _otpControllers) {
      c.clear();
    }

    _startTimer();

    // Resend email OTP in a real implementation
    // await _sendEmailOtp(widget.email);
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 32),

            Text(
              'Reset Password',
              style: FontUtils.titleM(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the OTP sent to ${widget.email} and set a new password',
              style: FontUtils.small(),
            ),
            const SizedBox(height: 32),

            /// OTP INPUT
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_otpLength, (index) {
                return SizedBox(
                  width: 44,
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _otpFocusNodes[index],
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(counterText: ''),
                    onChanged: (v) => _onOtpChanged(index, v),
                  ),
                );
              }),
            ),

            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatTime(_secondsLeft), style: FontUtils.small()),
                GestureDetector(
                  onTap: _secondsLeft == 0 ? _handleResend : null,
                  child: Text(
                    'Resend OTP',
                    style: FontUtils.buttonLink(
                      color: _secondsLeft == 0
                          ? AppColors.brandBlue
                          : AppColors.brandBlue.withOpacity(0.5),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// NEW PASSWORD
            TextField(
              controller: _newPasswordController,
              obscureText: _obscureNewPassword,
              decoration: const InputDecoration(hintText: 'New Password'),
            ),
            const SizedBox(height: 16),

            /// CONFIRM PASSWORD
            TextField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              decoration: const InputDecoration(hintText: 'Confirm Password'),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: FontUtils.error()),
              ),

            const Spacer(),

            AppTextButton(
              text: _isLoading ? 'Resetting...' : 'Reset Password',
              onPressed: _isLoading ? null : _handleResetPassword,
              isPrimary: false,
            ),
          ],
        ),
      ),
    );
  }
}
