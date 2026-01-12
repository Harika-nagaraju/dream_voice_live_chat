import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/app_text_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ForgotPasswordScreen({super.key, this.onBack});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  String? _error;
  bool _loading = false;

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  Future<void> _sendResetLink() async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _error = 'Enter valid email');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      // Show success message and navigate back
      if (mounted) {
        setState(() {
          _loading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Password reset email sent to $email'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context); // Go back to previous screen
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Failed to send reset email. Please try again.';
        });
      }
    }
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
              onPressed: widget.onBack ?? () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios),
            ),
            const SizedBox(height: 32),
            Text(
              'Forgot Password',
              style: FontUtils.titleM(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your email to reset password',
              style: FontUtils.small(),
            ),
            const SizedBox(height: 32),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(hintText: 'Email address'),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: FontUtils.error()),
              ),

            const SizedBox(height: 24),
            AppTextButton(
              text: 'Send Reset Link',
              onPressed: _loading ? null : _sendResetLink,
              isPrimary: false,
            ),
          ],
        ),
      ),
    );
  }
}
