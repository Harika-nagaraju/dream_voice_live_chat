// lib/screens/profile/edit_profile_screen.dart
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class EditProfileScreen extends StatefulWidget {
  // Use mobile from login API. Replace with dynamic value after login integration.
  final String mobile;
  const EditProfileScreen({super.key, required this.mobile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Sarah Wilson',
  );
  final TextEditingController _bioController = TextEditingController(
    text: 'Music lover | Host | Entertainer 🎵',
  );
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  String _gender = 'Female';
  String _country = 'United States';
  String _language = 'English';

  // For dummy avatar state
  bool _hasAvatar = true;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _usernameController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Let gradient handle background fully
      backgroundColor: Colors.transparent,
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgGradientStart,
              AppColors.bgGradientMid1,
              AppColors.bgGradientMid2,
              AppColors.bgGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== TOP BAR =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.glassSurface,
                          border: Border.all(color: AppColors.stroke),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text('Edit Profile', style: FontUtils.titleM()),
                    GestureDetector(
                      onTap: _handleSave,
                      child: Text('Save', style: FontUtils.buttonLink()),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ===== AVATAR =====
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFDEAFD), Color(0xFFE4F0FF)],
                              ),
                              border: Border.all(
                                color: AppColors.white.withOpacity(0.9),
                                width: 4,
                              ),
                            ),
                            child: ClipOval(
                              child: _hasAvatar
                                  ? Image.asset(
                                      'assets/avatars/dj_sarah.jpg',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _avatarPlaceholder(),
                                    )
                                  : _avatarPlaceholder(),
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: _changeAvatar,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.brandPurple,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.shadowPrimary,
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 18,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ===== NAME =====
                _buildLabel('Name'),
                const SizedBox(height: 8),
                GlassCard(
                  borderRadius: BorderRadius.circular(26),
                  color: AppColors.glassSurfaceStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: _nameController,
                    style: FontUtils.input(),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: 'Enter your name',
                      hintStyle: FontUtils.inputPlaceholder(),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ===== BIO =====
                _buildLabel('Bio'),
                const SizedBox(height: 8),
                GlassCard(
                  borderRadius: BorderRadius.circular(26),
                  color: AppColors.glassSurfaceStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  child: TextField(
                    controller: _bioController,
                    maxLines: 3,
                    style: FontUtils.input(),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Tell something about yourself',
                      hintStyle: FontUtils.inputPlaceholder(),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ===== GENDER =====
                _buildLabel('Gender'),
                const SizedBox(height: 8),
                _DropdownField(
                  value: _gender,
                  items: const [
                    'Female',
                    'Male',
                    'Non-binary',
                    'Prefer not to say',
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                ),

                const SizedBox(height: 18),

                // ===== USERNAME =====
                _buildLabel('Username'),
                const SizedBox(height: 8),
                GlassCard(
                  borderRadius: BorderRadius.circular(26),
                  color: AppColors.glassSurfaceStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: _usernameController,
                    style: FontUtils.input(),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: 'Enter your username',
                      hintStyle: FontUtils.inputPlaceholder(),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ...existing code...

                // ===== MOBILE (READ-ONLY) =====
                _buildLabel('Mobile'),
                const SizedBox(height: 8),
                GlassCard(
                  borderRadius: BorderRadius.circular(26),
                  color: AppColors.glassSurfaceStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: TextEditingController(text: widget.mobile),
                    enabled: false,
                    keyboardType: TextInputType.phone,
                    style: FontUtils.input(),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: 'Mobile',
                      hintStyle: FontUtils.inputPlaceholder(),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ===== DATE OF BIRTH =====
                _buildLabel('Date of Birth'),
                const SizedBox(height: 8),
                GlassCard(
                  borderRadius: BorderRadius.circular(26),
                  color: AppColors.glassSurfaceStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: _dobController,
                    readOnly: true,
                    style: FontUtils.input(),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: 'YYYY-MM-DD',
                      hintStyle: FontUtils.inputPlaceholder(),
                      suffixIcon: Icon(Icons.calendar_today, size: 18),
                    ),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime(2000, 1, 1),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        _dobController.text = "${picked.toLocal()}".split(
                          ' ',
                        )[0];
                      }
                    },
                  ),
                ),
                const SizedBox(height: 18),

                // ===== LANGUAGE =====
                _buildLabel('Language'),
                const SizedBox(height: 8),
                _DropdownField(
                  value: _language,
                  items: const [
                    'English',
                    'Hindi',
                    'Spanish',
                    'French',
                    'German',
                  ],
                  onChanged: (v) => setState(() => _language = v),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== Helpers =====

  Widget _avatarPlaceholder() {
    return Container(
      color: AppColors.glassSurface,
      child: Icon(Icons.person, size: 48, color: AppColors.textSecondary),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: FontUtils.small(
        color: AppColors.textSecondary,
      ).copyWith(fontWeight: FontWeight.w500),
    );
  }

  void _changeAvatar() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.gray2,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Change profile photo', style: FontUtils.titleS()),
            const SizedBox(height: 16),
            _AvatarOptionRow(
              icon: Icons.photo_library_outlined,
              label: 'Choose from gallery',
              onTap: () {
                Navigator.pop(context);
                // Dummy behaviour: just ensure avatar is "on"
                setState(() => _hasAvatar = true);
                _showSnack('Pretending to pick from gallery 😉');
              },
            ),
            _AvatarOptionRow(
              icon: Icons.photo_camera_outlined,
              label: 'Take a photo',
              onTap: () {
                Navigator.pop(context);
                setState(() => _hasAvatar = true);
                _showSnack('Pretending to open camera 📷');
              },
            ),
            _AvatarOptionRow(
              icon: Icons.delete_outline,
              label: 'Remove photo',
              isDestructive: true,
              onTap: () {
                Navigator.pop(context);
                setState(() => _hasAvatar = false);
                _showSnack('Profile photo removed');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleSave() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final mobile = widget.mobile;
    final dob = _dobController.text.trim();
    final bio = _bioController.text.trim();
    final gender = _gender;
    final country = _country;
    // ...existing code...

    if (name.isEmpty || username.isEmpty || dob.isEmpty) {
      _showSnack('Please fill all required fields');
      return;
    }

    final payload = {
      "uid":
          username, // For now, use username as uid. Replace with real uid after login integration.
      "name": name,
      "username": username,
      // "email": email,
      "mobile": mobile,
      "gender": gender,
      "dob": dob,
      "country": country,
      "bio": bio,
      // "fcmToken": "", // Not needed as per user
    };

    try {
      final response = await _registerUser(payload);
      if (response["status"] == 200) {
        _showSnack('User registered successfully');
        // Optionally, navigate or update state
      } else {
        _showSnack(response["message"] ?? 'Registration failed');
      }
    } catch (e) {
      _showSnack('Error: $e');
    }
  }

  Future<Map<String, dynamic>> _registerUser(Map<String, dynamic> data) async {
    final url = Uri.parse('http://194.61.31.96:5000/app/auth/register');
    final response = await Future.delayed(
      const Duration(milliseconds: 500),
      () async {
        // Use http package in real code. Here, just simulate success for demo.
        // final res = await http.post(url, body: jsonEncode(data), headers: {'Content-Type': 'application/json'});
        // return jsonDecode(res.body);
        return {
          "status": 200,
          "isDisplayMessage": true,
          "message": "User registered successfully",
          "recordList": [data],
          "totalRecords": 1,
          "token": "",
        };
      },
    );
    return response;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: FontUtils.caption(color: AppColors.white)),
        backgroundColor: AppColors.richBlack.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ========== DROPDOWN FIELD ==========

class _DropdownField extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _DropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(26),
      color: AppColors.glassSurfaceStrong,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _openSheet(context),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(child: Text(value, style: FontUtils.input())),
              Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.gray2,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ...items.map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  item,
                  style: FontUtils.body(
                    color: item == value
                        ? AppColors.brandPurple
                        : AppColors.textPrimary,
                  ),
                ),
                trailing: item == value
                    ? Icon(Icons.check, size: 20, color: AppColors.brandPurple)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  onChanged(item);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== AVATAR SHEET ROW ==========

class _AvatarOptionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _AvatarOptionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label, style: FontUtils.body(color: color)),
      onTap: onTap,
    );
  }
}
