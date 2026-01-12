import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/app_text_button.dart';

// Reuse GlassCloseButton, GlassTextField, GlassDropdown
import 'create_audio_room_screen.dart';

class CreateVideoRoomScreen extends StatefulWidget {
  const CreateVideoRoomScreen({super.key});

  @override
  State<CreateVideoRoomScreen> createState() =>
      _CreateVideoRoomScreenState();
}

class _CreateVideoRoomScreenState extends State<CreateVideoRoomScreen> {
  final TextEditingController _roomNameController = TextEditingController();

  String? _selectedCategory;
  String? _selectedLanguage;
  bool _isPublic = true;
  String? _roomPassword;

  bool _hasCoverImage = false;
  File? _coverImageFile;

  final _categories = ['Party', 'Vlog', 'Games', 'Music', 'Talk Show'];
  final _languages = ['English', 'Hindi', 'Telugu', 'Tamil', 'Other'];

  @override
  void initState() {
    super.initState();
    _roomNameController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    super.dispose();
  }

  bool get _canCreate =>
      _roomNameController.text.trim().isNotEmpty &&
      _selectedCategory != null &&
      _selectedLanguage != null;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCloseButton(onTap: () => Navigator.pop(context)),
              const SizedBox(height: 16),

              Text(
                'Create Video Room',
                style: FontUtils.titleM(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 24),

              // Room name
              Text(
                'Room Name',
                style: FontUtils.small(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              GlassTextField(
                controller: _roomNameController,
                hintText: 'Enter room name',
              ),
              const SizedBox(height: 18),

              // Category
              Text(
                'Category',
                style: FontUtils.small(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              GlassDropdown(
                value: _selectedCategory,
                hint: 'Select category',
                items: _categories,
                onChanged: (val) {
                  setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 18),

              // Language
              Text(
                'Language',
                style: FontUtils.small(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              GlassDropdown(
                value: _selectedLanguage,
                hint: 'Select language',
                items: _languages,
                onChanged: (val) {
                  setState(() => _selectedLanguage = val);
                },
              ),
              const SizedBox(height: 18),

              // Public / Private
              InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: _openPrivacySheet,
                child: GlassCard(
                  height: 84,
                  borderRadius: BorderRadius.circular(26),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: (_isPublic
                                  ? AppColors.successBg
                                  : AppColors.errorBg),
                        ),
                        child: Icon(
                          _isPublic
                              ? Icons.public_rounded
                              : Icons.lock_rounded,
                          size: 18,
                          color: _isPublic
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isPublic ? 'Public Room' : 'Private Room',
                              style:
                                  FontUtils.body(color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isPublic
                                  ? 'Anyone can join your stream'
                                  : (_roomPassword != null
                                      ? 'Only users with password can join'
                                      : 'Room is private'),
                              style: FontUtils.caption(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isPublic,
                        activeThumbColor: AppColors.white,
                        activeTrackColor: AppColors.brandPurple,
                        onChanged: (v) {
                          setState(() => _isPublic = v);
                          if (!v) {
                            _openPrivacySheet();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Cover image
              Text(
                'Cover Image (Optional)',
                style: FontUtils.small(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: _openCoverImageSheet,
                child: GlassCard(
                  height: 150,
                  borderRadius: BorderRadius.circular(26),
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: _hasCoverImage && _coverImageFile != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.file(
                                  _coverImageFile!,
                                  height: 120,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => 
                                    Container(
                                      height: 120,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: AppColors.gray1,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Icon(Icons.error_outline, color: Colors.red),
                                    ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Tap to change cover image',
                                style: FontUtils.small(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: AppColors.brandPurple.withOpacity(0.1),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_outlined,
                                  color: AppColors.brandPurple,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Upload Cover Image',
                                style: FontUtils.small(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              AppTextButton(
                text: 'Create Video Room',
                height: 52,
                borderRadius: BorderRadius.circular(26),
                isPrimary: _canCreate,
                backgroundColor: _canCreate
                    ? null
                    : AppColors.white.withOpacity(0.85),
                textColor: _canCreate
                    ? AppColors.white
                    : AppColors.textSecondary,
                onPressed: () {
                  if (!_canCreate) {
                    _showSnack('Fill all required fields to continue');
                    return;
                  }
                  // TODO: navigate to actual video live screen
                  _showSnack('Video room created (dummy)');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== Helpers =====

  void _openPrivacySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool localIsPrivate = !_isPublic;
        final TextEditingController passwordController =
            TextEditingController(text: _roomPassword ?? '');

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.gray2,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      'Room privacy',
                      style: FontUtils.titleS(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Set your room to public or private with a password.',
                      style: FontUtils.caption(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Make room private (password)',
                        style: FontUtils.body(color: AppColors.textPrimary),
                      ),
                      value: localIsPrivate,
                      activeColor: AppColors.brandPurple,
                      onChanged: (value) {
                        setModalState(() => localIsPrivate = value);
                      },
                    ),
                    if (localIsPrivate) ...[
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: GlassCard(
                          borderRadius: BorderRadius.circular(22),
                          color: AppColors.inputFill,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: TextField(
                            controller: passwordController,
                            obscureText: true,
                            style: FontUtils.input(color: AppColors.textPrimary),
                            cursorColor: AppColors.brandPurple,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              hintText: 'Set room password',
                              hintStyle: FontUtils.inputPlaceholder(),
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isPublic = !localIsPrivate;
                            _roomPassword = localIsPrivate &&
                                    passwordController.text.trim().isNotEmpty
                                ? passwordController.text.trim()
                                : null;
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.brandBlue,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: Text(
                          'Save',
                          style: FontUtils.button(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _hasCoverImage = true;
          _coverImageFile = File(pickedFile.path);
        });
        _showSnack('Image selected successfully');
      }
    } catch (e) {
      _showSnack('Failed to pick image: ${e.toString()}');
    }
  }

  Future<bool> _checkAndRequestPermission(Permission permission) async {
    if (await permission.isGranted) {
      return true;
    } else {
      var result = await permission.request();
      return result.isGranted;
    }
  }

  void _openCoverImageSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                Text(
                  'Cover Image',
                  style: FontUtils.titleS(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.gray1.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.brandPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.photo_library_outlined,
                            color: AppColors.brandPurple,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'Choose from gallery',
                          style: FontUtils.body(color: AppColors.textPrimary),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                        onTap: () async {
                          Navigator.pop(context);
                          if (await _checkAndRequestPermission(Permission.photos) ||
                              await _checkAndRequestPermission(Permission.storage)) {
                            await _pickImage(ImageSource.gallery);
                          } else {
                            _showSnack('Gallery permission denied');
                          }
                        },
                      ),
                      const Divider(height: 1, thickness: 1, color: AppColors.gray2),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.brandBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.photo_camera_outlined,
                            color: AppColors.brandBlue,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'Take a photo',
                          style: FontUtils.body(color: AppColors.textPrimary),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                        onTap: () async {
                          Navigator.pop(context);
                          if (await _checkAndRequestPermission(Permission.camera)) {
                            await _pickImage(ImageSource.camera);
                          } else {
                            _showSnack('Camera permission denied');
                          }
                        },
                      ),
                    ],
                  ),
                ),
                if (_hasCoverImage) ...[
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                    ),
                    title: Text(
                      'Remove cover image',
                      style: FontUtils.body(color: AppColors.error),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _hasCoverImage = false;
                        _coverImageFile = null;
                      });
                      _showSnack('Cover image removed');
                    },
                  ),
                ],
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: FontUtils.body(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: FontUtils.caption(color: AppColors.white),
        ),
        backgroundColor: AppColors.richBlack.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
