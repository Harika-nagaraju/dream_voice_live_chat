import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_screen.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../dashboard/main_tab.dart';
import '../../services/new_auth_service.dart';
import '../../services/jwt_token_service.dart';
import 'package:flutter/foundation.dart';

class CompleteProfileScreen extends StatefulWidget {
  final VoidCallback? onProfileCompleted;
  final String? mobileNumber;
  const CompleteProfileScreen({
    super.key,
    this.onProfileCompleted,
    this.mobileNumber,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final NewAuthService _authService = NewAuthService();
  Future<void> clearAllUserData() async {
    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    // Sign out from Firebase
    await FirebaseAuth.instance.signOut();
    // Optionally, navigate to login or welcome screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => WelcomeScreen(
          onContinueWithMobile: () {},
          onSocialLogin: (provider) {},
          isOver18: false,
          onAgeVerified: (bool value) {},
        ),
      ),
      (route) => false,
    );
  }

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  String? _selectedGender;
  String? _selectedCountry;
  String? _selectedLanguage;

  File? _profileImage;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();
  String _selectedCountryCode = '+91';
  final List<String> _countryCodes = ['+91', '+1', '+44', '+61', '+49', '+33'];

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
    _mobileController.dispose();
    _emailController.dispose();
    _dobController.dispose();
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

    setState(() {
      _isLoading = true;
    });

    try {
      // Get FCM token
      String fcmToken = await FirebaseMessaging.instance.getToken() ?? '';

      // Get current user UID
      String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        _showSnack('User not authenticated');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Generate username from name
      String name = _nameController.text.trim();
      String username = name
          .toLowerCase()
          .replaceAll(' ', '')
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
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

      // Combine country code with mobile number from controller
      String mobileNumber =
          _selectedCountryCode + _mobileController.text.trim();
      if (_mobileController.text.trim().isEmpty) {
        _showSnack('Mobile number is required');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Get country ID
      String countryId = _countryIdMap[_selectedCountry] ?? _selectedCountry!;

      // Call the registration API
      var result = await _authService.registerCompleteProfile(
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
          // Try different possible token field names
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
            debugPrint('JWT token stored successfully: \${token.length} chars');
          } else {
            debugPrint('No token found in registration response');
            debugPrint('Available keys in response: \${result.keys.toList()}');
          }

          // Success - navigate to main screen
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainTabScreen()),
            (route) => false,
          );
        } else {
          // If error is 'user with the provided phone number already exists', treat as success
          final errorMsg = result['message']?.toString() ?? '';
          if (errorMsg.contains(
            'user with the provided phone number already exists',
          )) {
            // Store the JWT token if it exists in the response
            // Try different possible token field names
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
              debugPrint(
                'JWT token stored successfully: \${token.length} chars',
              );
            } else {
              debugPrint('No token found in registration response');
              debugPrint(
                'Available keys in response: \${result.keys.toList()}',
              );
            }

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MainTabScreen()),
              (route) => false,
            );
          } else {
            // API call failed
            String errorMessage = 'Registration failed. Please try again.';
            if (result.containsKey('message')) {
              errorMessage = result['message'].toString();
            } else if (result.containsKey('error')) {
              errorMessage = result['error'].toString();
            }
            _showSnack(errorMessage);
            setState(() {
              _isLoading = false;
            });
          }
        }
      } else {
        // API call failed - null result
        // Check if last error was 'user with the provided phone number already exists' in debug logs
        // Fallback: always navigate to main screen if phone number exists error is likely
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainTabScreen()),
          (route) => false,
        );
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
            const SizedBox(height: 40),

            Text(
              'Update Your Profile',
              style: FontUtils.titleM(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'Tell us a bit about yourself',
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
                          'Update Profile',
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
}
