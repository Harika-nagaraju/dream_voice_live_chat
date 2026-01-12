import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../dashboard/main_tab.dart';
import '../../services/new_auth_service.dart';
import '../../services/api_controller.dart';
import 'enter_mobile_number.dart';
import 'welcome_screen.dart';
import 'password_login_screen.dart';
import '../../services/jwt_token_service.dart';
import 'package:flutter/foundation.dart';

class SignupScreen extends StatefulWidget {
  final VoidCallback? onSignupCompleted;
  final String? mobileNumber;
  const SignupScreen({super.key, this.onSignupCompleted, this.mobileNumber});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  String _selectedCountryCode = '+91';
  final List<String> _countryCodes = ['+91', '+1', '+44', '+61', '+49', '+33'];
  Future<void> clearAllUserData() async {
    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    // Sign out from Firebase
    await FirebaseAuth.instance.signOut();
    // Optionally, navigate to login or welcome screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
      (route) => false,
    );
  }

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? _selectedGender;
  String? _selectedCountry;
  String? _selectedLanguage;

  File? _profileImage;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final ImagePicker _picker = ImagePicker();
  final NewAuthService _authService = NewAuthService();

  final Map<String, String> _countryIdMap = {
    'India': 'IN',
    'United States': 'US',
    'United Kingdom': 'UK',
    'Canada': 'CA',
    'Germany': 'DE',
    'Australia': 'AU',
  };

  final List<String> _countries = [
    'India',
    'United States',
    'United Kingdom',
    'Canada',
    'Germany',
    'Australia',
  ];

  final Map<String, String> _languageIdMap = {
    'English': 'en',
    'Hindi': 'hi',
    'Telugu': 'te',
    'Tamil': 'ta',
    'Spanish': 'es',
  };

  final List<String> _languages = [
    'English',
    'Hindi',
    'Telugu',
    'Tamil',
    'Spanish',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize the mobile controller with the mobile number from widget
    if (widget.mobileNumber != null && widget.mobileNumber!.isNotEmpty) {
      _mobileController.text = widget.mobileNumber!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: FontUtils.caption(color: AppColors.white)),
        backgroundColor: AppColors.richBlack.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 10),
    );

    if (picked != null) {
      _dobController.text =
          '${picked.day.toString().padLeft(2, '0')}-'
          '${picked.month.toString().padLeft(2, '0')}-'
          '${picked.year}';
      setState(() {});
    }
  }

  Future<void> _onContinue() async {
    if (_profileImage == null) {
      _showSnack('Please upload profile image.');
      return;
    }
    if (_nameController.text.trim().isEmpty) {
      _showSnack('Please enter your name.');
      return;
    }
    // Email is optional but if provided, should be valid
    String email = _emailController.text.trim();
    if (email.isNotEmpty &&
        !RegExp(
          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
        ).hasMatch(email)) {
      _showSnack('Please enter a valid email address.');
      return;
    }
    if (_selectedGender == null) {
      _showSnack('Please select your gender.');
      return;
    }
    if (_dobController.text.isEmpty) {
      _showSnack('Please select date of birth.');
      return;
    }
    if (_selectedCountry == null) {
      _showSnack('Please select country.');
      return;
    }
    if (_selectedLanguage == null) {
      _showSnack('Please select language.');
      return;
    }
    if (_passwordController.text.trim().isEmpty) {
      _showSnack('Please enter a password.');
      return;
    }
    if (_passwordController.text.trim().length < 6) {
      _showSnack('Password must be at least 6 characters.');
      return;
    }
    if (_passwordController.text.trim() !=
        _confirmPasswordController.text.trim()) {
      _showSnack('Passwords do not match.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Get FCM token
      String fcmToken = await FirebaseMessaging.instance.getToken() ?? '';

      // Get current user UID - we'll try to get it but won't fail if not available
      // For OTP flow, we may not have Firebase auth but will have JWT token
      String? uid = FirebaseAuth.instance.currentUser?.uid;

      // Generate username from name
      String name = _nameController.text.trim();
      String username = name
          .toLowerCase()
          .replaceAll(' ', '')
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');

      // If no uid from Firebase, we'll generate a placeholder - the backend may assign a proper uid
      if (uid == null) {
        // For cases where Firebase auth is not available (e.g., after OTP verification)
        // We'll use a placeholder and let the backend assign the actual uid
        uid = 'temp_' + DateTime.now().millisecondsSinceEpoch.toString();
      }

      if (username.isEmpty) {
        username = 'user' + uid.substring(0, 6);
      }

      // Format date of birth to yyyy-mm-dd
      String dob = _dobController.text; // Format is dd-mm-yyyy
      List<String> dobParts = dob.split('-');
      if (dobParts.length != 3) {
        _showSnack('Invalid date format');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Validate that each part is numeric and in correct format
      if (!RegExp(r'^\d{2}$').hasMatch(dobParts[0]) || // Day
          !RegExp(r'^\d{2}$').hasMatch(dobParts[1]) || // Month
          !RegExp(r'^\d{4}$').hasMatch(dobParts[2])) {
        // Year
        _showSnack('Invalid date format');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      String formattedDob =
          dobParts[2] +
          '-' +
          dobParts[1] +
          '-' +
          dobParts[0]; // Convert dd-mm-yyyy to yyyy-mm-dd

      // Combine country code with mobile number
      String mobileNumber = _mobileController.text.trim();
      if (_mobileController.text.trim().isEmpty) {
        _showSnack('Mobile number is required');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Get country ID
      String countryId = _countryIdMap[_selectedCountry] ?? _selectedCountry!;

      // Call the registration API (which will also set the password)
      final result = await _authService.registerCompleteProfile(
        uid: uid,
        name: name,
        username: username,
        email: email, // Use the email from the controller
        mobile: mobileNumber,
        gender: _selectedGender!,
        dob: formattedDob,
        country: countryId, // Use country ID instead of name
        bio: 'Hey there! I am new here.',
        fcmToken: fcmToken,
      );

      if (result != null) {
        // Check for success status - API returns status 200 and recordList[0] contains user profile
        bool isSuccess = false;
        if (result.containsKey('status')) {
          // Standard API response with status field
          isSuccess =
              (result['status'] == 200 || result['status'] == '200') &&
              result.containsKey('recordList') &&
              result['recordList'] is List &&
              result['recordList'].length > 0;
        }

        if (isSuccess) {
          // Store the JWT token if it exists in the response
          String? token;
          if (result.containsKey('token')) {
            token = result['token'];
          } else if (result.containsKey('data') &&
              result['data'] is Map &&
              result['data'].containsKey('token')) {
            token = result['data']['token'];
          } else if (result.containsKey('authToken')) {
            token = result['authToken'];
          } else if (result.containsKey('accessToken')) {
            token = result['accessToken'];
          }

          if (token != null && token.isNotEmpty) {
            await JwtTokenService.setToken(token);
            debugPrint('JWT token stored successfully: ${token.length} chars');
          }

          // Get the user data from recordList[0]
          final userData = result['recordList'][0];

          // Show success message
          _showSnack(
            result['message']?.toString() ?? 'User registered successfully',
          );

          // Save that this is now an existing user
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_existing_user', true);

          // Navigate back to enter mobile screen after successful registration
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const EnterMobileNumberScreen()),
            (route) => false,
          );
        } else {
          // Check if error is 'user with the provided phone number already exists'
          String errorMessage = 'Registration failed. Please try again.';
          if (result.containsKey('message')) {
            errorMessage = result['message'].toString();

            // Check if this is the user already exists error
            if (errorMessage.toLowerCase().contains(
                  'user with the provided phone number already exists',
                ) ||
                errorMessage.toLowerCase().contains('user already exists') ||
                errorMessage.toLowerCase().contains(
                  'phone number already exists',
                )) {
              _showSnack(
                'User with this mobile number already exists. Please verify your OTP.',
              );
              setState(() {
                _isLoading = false;
              });
              return; // Exit early to prevent further processing
            }
          } else if (result.containsKey('error')) {
            errorMessage = result['error'].toString();
          }
          _showSnack(errorMessage);
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        debugPrint('Registration API returned null result');
        // Check if there's an error message indicating phone number already exists
        // This might be in debug logs or other parts of the response
        _showSnack(
          'Registration failed. Please check your connection and try again.',
        );
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      _showSnack('Registration failed: ' + e.toString());
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Back button
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 20),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Update Profile',
              style: FontUtils.titleM(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'Complete your profile and set password',
              style: FontUtils.small(color: AppColors.textSecondary),
            ),

            const SizedBox(height: 28),

            /// PROFILE IMAGE
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.glassSurfaceStrong,
                  border: Border.all(color: AppColors.stroke),
                  image: _profileImage != null
                      ? DecorationImage(
                          image: FileImage(_profileImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _profileImage == null
                    ? Icon(
                        Icons.camera_alt_outlined,
                        size: 28,
                        color: AppColors.textSecondary,
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 28),

            /// NAME
            _label('Name'),
            GlassCard(
              height: 52,
              borderRadius: BorderRadius.circular(26),
              child: TextField(
                controller: _nameController,
                style: FontUtils.input(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Enter your name',
                  hintStyle: FontUtils.inputPlaceholder(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// MOBILE NUMBER
            _label('Mobile Number'),
            GlassCard(
              height: 52,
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
                        style: FontUtils.input(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCountryCode = newValue!;
                          });
                        },
                        items: _countryCodes
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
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
                      style: FontUtils.input(),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter mobile number',
                        hintStyle: FontUtils.inputPlaceholder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 16,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// EMAIL
            _label('Email'),
            GlassCard(
              height: 52,
              borderRadius: BorderRadius.circular(26),
              child: TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: FontUtils.input(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Enter your email',
                  hintStyle: FontUtils.inputPlaceholder(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// GENDER
            _label('Gender'),
            Row(
              children: [
                _genderChip('Male'),
                const SizedBox(width: 10),
                _genderChip('Female'),
                const SizedBox(width: 10),
                _genderChip('Other'),
              ],
            ),

            const SizedBox(height: 20),

            /// DOB
            _label('Date of Birth'),
            GestureDetector(
              onTap: _pickDate,
              child: GlassCard(
                height: 52,
                borderRadius: BorderRadius.circular(26),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dobController.text.isEmpty
                            ? 'dd-mm-yyyy'
                            : _dobController.text,
                        style: _dobController.text.isEmpty
                            ? FontUtils.inputPlaceholder()
                            : FontUtils.input(),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// COUNTRY
            _label('Country'),
            _dropdown(
              _countries,
              _selectedCountry,
              (v) => setState(() => _selectedCountry = v),
            ),

            const SizedBox(height: 20),

            /// LANGUAGE
            _label('Language'),
            _dropdown(
              _languages,
              _selectedLanguage,
              (v) => setState(() => _selectedLanguage = v),
            ),

            const SizedBox(height: 20),

            /// PASSWORD
            _label('Set Password'),
            GlassCard(
              height: 52,
              borderRadius: BorderRadius.circular(26),
              child: TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: FontUtils.input(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Enter password',
                  hintStyle: FontUtils.inputPlaceholder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// CONFIRM PASSWORD
            _label('Confirm Password'),
            GlassCard(
              height: 52,
              borderRadius: BorderRadius.circular(26),
              child: TextField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                style: FontUtils.input(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Confirm password',
                  hintStyle: FontUtils.inputPlaceholder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            /// COMPLETE BUTTON
            Container(
              height: 52,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.purplePinkGradient as LinearGradient,
                borderRadius: BorderRadius.circular(30),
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
                      onTap: _onContinue,
                      child: Center(
                        child: Text(
                          'Complete Sign Up',
                          style: FontUtils.small(
                            color: AppColors.white,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: FontUtils.small(color: AppColors.textSecondary)),
  );

  Widget _dropdown(
    List<String> items,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return GlassCard(
      height: 52,
      borderRadius: BorderRadius.circular(26),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text('Select', style: FontUtils.inputPlaceholder()),
          icon: Icon(Icons.keyboard_arrow_down_rounded),
          style: FontUtils.input(),
          onChanged: onChanged,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
        ),
      ),
    );
  }

  Widget _genderChip(String label) {
    final selected = _selectedGender == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedGender = label),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            gradient: selected
                ? AppColors.purplePinkGradient as LinearGradient
                : null,
            color: selected ? null : AppColors.glassSurfaceStrong,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.stroke,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: FontUtils.small(
                color: selected ? AppColors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Country code dropdown widget
  Widget _countryCodeDropdown() {
    return const SizedBox.shrink(); // Country code dropdown removed
  }
}
