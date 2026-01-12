import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/new_auth_service.dart';
import '../../services/phone_auth_service.dart';
import 'package:flutter/foundation.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../dashboard/main_tab.dart';
import 'complete_profile_screen.dart';
import 'signup_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String? verificationId;
  final String? password; // Not used in new flow
  final bool? isNewUser;
  final VoidCallback? onBack;
  final VoidCallback? onVerified;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.verificationId,
    this.password,
    this.isNewUser,
    this.onBack,
    this.onVerified,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const int _otpLength = 6;
  static const int _initialSeconds = 90;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  String _verificationId = "";
  bool _isVerifying = false; // Track verification state
  bool _isVerified = false; // Track if verification is completed
  final NewAuthService _authService = NewAuthService();

  int _secondsLeft = _initialSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (_) => FocusNode());
    _startTimer();

    // Use the verificationId passed from the EnterMobileNumberScreen
    if (widget.verificationId != null && widget.verificationId!.isNotEmpty) {
      setState(() {
        _verificationId = widget.verificationId!;
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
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
        setState(() {
          _secondsLeft = 0;
        });
      } else {
        setState(() {
          _secondsLeft--;
        });
      }
    });
  }

  String get _otpCode => _controllers.map((c) => c.text).join();

  bool get _isOtpComplete =>
      _otpCode.length == _otpLength && !_otpCode.contains(RegExp(r'[^0-9]'));

  void _onOtpChanged(int index, String value) {
    if (value.length > 1) {
      // keep only last digit if user pastes
      _controllers[index].text = value[value.length - 1];
      _controllers[index].selection = const TextSelection.collapsed(offset: 1);
    }

    // move to next box if not last and current has a value
    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    setState(() {});
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _handleVerify() async {
    if (!_isOtpComplete) return;

    setState(() {
      _isVerifying = true;
    });

    try {
      // Check if this is a test phone number
      if (PhoneAuthService.isTestPhoneNumber(widget.phoneNumber)) {
        String? expectedOtp = PhoneAuthService.getTestOtp(widget.phoneNumber);
        if (expectedOtp == _otpCode) {
          // This is a test number with correct OTP - simulate successful verification
          // Save that this is now an existing user
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_existing_user', true);

          // Navigate directly to dashboard as per Firebase OTP verification rules
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainTabScreen()),
          );
          return;
        } else {
          throw FirebaseAuthException(
            code: 'invalid-verification-code',
            message: 'Invalid OTP code for test number',
          );
        }
      }

      // Only verify OTP using Firebase
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: _otpCode,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);

      // Save that this is now an existing user
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_existing_user', true);

      // After successful OTP verification, navigate directly to dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainTabScreen()),
      );
    } catch (e) {
      setState(() {
        _isVerifying = false;
        String errorMessage = 'Invalid OTP. Please try again.';
        if (e is FirebaseAuthException) {
          switch (e.code) {
            case 'invalid-verification-code':
              errorMessage = 'Invalid OTP code. Please try again.';
              break;
            case 'session-expired':
              errorMessage = 'Session expired. Please request a new OTP.';
              break;
            case 'channel-error':
              errorMessage =
                  'Authentication service unavailable. Try using a test phone number or test on a real device.';
              break;
            default:
              errorMessage = 'Verification failed: ${e.message}';
          }
        } else {
          errorMessage = 'Verification failed: ${e.toString()}';
        }
        _showError(errorMessage);
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _resendOtp() async {
    if (_secondsLeft > 0) return;

    setState(() {
      _isVerifying = true;
    });

    try {
      // Check if this is a test phone number
      if (PhoneAuthService.isTestPhoneNumber(widget.phoneNumber)) {
        // For test numbers, just show success message
        String testVerificationId =
            'test_verification_${DateTime.now().millisecondsSinceEpoch}';
        setState(() {
          _verificationId = testVerificationId;
        });
        _startTimer();
        _showError('New OTP sent successfully (test mode)');
        return;
      }

      // For resending OTP, use Firebase Authentication
      final phoneAuthService = PhoneAuthService();
      await phoneAuthService.sendOtp(
        phoneNumber: widget.phoneNumber,
        onCodeSent: (String verificationId, int? resendToken) {
          setState(() {
            _verificationId = verificationId;
          });
          _startTimer();
          _showError('New OTP sent successfully');
        },
        onVerificationFailed: (FirebaseAuthException error) {
          // Check if this is a common configuration issue
          String errorMessage = 'Failed to send OTP: ${error.message}';
          if (error.code == 'invalid-phone-number' ||
              error.code.contains('app-not-authorized')) {
            errorMessage =
                'Configuration issue detected. Please use test numbers: +11234567890, +919440531512, etc.';
          } else if (error.code == 'channel-error') {
            errorMessage =
                'Authentication service unavailable. Please try test number +11234567890 with OTP 123456';
          }
          _showError(errorMessage);
        },
        onCodeAutoRetrievalTimeout: (String verificationId) {
          setState(() {
            _verificationId = verificationId;
          });
        },
      );
    } catch (e) {
      _showError('Failed to resend OTP. Please try again later.');
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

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
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                _BackButton(
                  onTap: widget.onBack ?? () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 40),

                Center(
                  child: Column(
                    children: [
                      // App Logo
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.purplePinkGradient,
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
                        'Verify OTP',
                        style: FontUtils.titleL(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 12),

                      Column(
                        children: [
                          Text(
                            "Enter the 6-digit code sent to \${widget.phoneNumber}",
                            style: FontUtils.small(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "For testing: Use +11234567890 with OTP 123456",
                            style: FontUtils.small(
                              color: AppColors.textSecondary.withOpacity(0.7),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // OTP Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _otpLength,
                    (index) => Container(
                      width: 48,
                      height: 64,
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
                        child: Container(
                          color: Colors.transparent,
                          child: TextFormField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(1),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: FontUtils.input(
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: '•',
                              hintStyle: FontUtils.inputPlaceholder(
                                color: AppColors.textSecondary,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            onChanged: (value) => _onOtpChanged(index, value),
                            onEditingComplete: () {
                              if (index < _otpLength - 1) {
                                _focusNodes[index + 1].requestFocus();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Timer and Resend
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'OTP expires in ${_formatTime(_secondsLeft)}',
                      style: FontUtils.small(
                        color: _secondsLeft == 0
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_secondsLeft == 0)
                      GestureDetector(
                        onTap: _isVerifying ? null : _resendOtp,
                        child: Text(
                          'Resend OTP',
                          style: FontUtils.small(
                            color: _isVerifying
                                ? AppColors.textDisabled
                                : AppColors.brandBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 32),

                // Verify Button
                Center(
                  child: Opacity(
                    opacity: _isVerifying ? 0.6 : 1.0,
                    child: IgnorePointer(
                      ignoring: _isVerifying,
                      child: Container(
                        height: 56,
                        width: 200,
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
                        child: _isVerifying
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
                                onTap: _isOtpComplete && !_isVerifying
                                    ? _handleVerify
                                    : null,
                                child: Center(
                                  child: Text(
                                    'Verify',
                                    style: FontUtils.medium(
                                      size: 16,
                                      color: AppColors.white,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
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
