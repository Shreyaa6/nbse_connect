import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/utils/image_permission_helper.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';

/// Screen allowing teachers to edit basic profile info, matching media_1795526607997_193f959c.jpg.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  String _selectedGender = 'Female';
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  XFile? _pickedImageFile;
  Uint8List? _webImageBytes;

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    _nameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phone);
    _selectedGender = user.gender;
    _webImageBytes = user.photoBytes;
    if (user.photoPath != null) {
      _pickedImageFile = XFile(user.photoPath!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _showImagePickerModal() async {
    final file = await ImagePermissionHelper.requestAccessAndPickImage(context);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _pickedImageFile = file;
        _webImageBytes = bytes;
      });
    }
  }

  ImageProvider _getAvatarImage() {
    if (_webImageBytes != null) {
      return MemoryImage(_webImageBytes!);
    } else if (!kIsWeb && _pickedImageFile != null) {
      return FileImage(File(_pickedImageFile!.path));
    }
    final user = AuthService.currentUser;
    if (user.photoPath != null && user.photoPath!.isNotEmpty) {
      if (user.photoPath!.startsWith('http')) {
        return NetworkImage(user.photoPath!);
      }
      if (user.photoPath!.startsWith('assets/')) {
        return AssetImage(user.photoPath!);
      }
    }
    if (user.email.toLowerCase() == 'vp.demo@example.com') {
      return const AssetImage('assets/images/vithuto_avatar.png');
    }
    return const AssetImage('assets/images/assets_img.png');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const NbseAppBar(),
      extendBody: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Big Circular Avatar matching media_1795526607997_193f959c.jpg
            // Clicking anywhere on the avatar allows changing the image
            Center(
              child: GestureDetector(
                onTap: _showImagePickerModal,
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 160,
                      width: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1E2229),
                        border: Border.all(
                          color: const Color(0xFFE5E7EB),
                          width: 2.0,
                        ),
                      ),
                      child: ClipOval(
                        child: Image(
                          image: _getAvatarImage(),
                          height: 160,
                          width: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: const Color(0xFF1E2229),
                            child: Center(
                              child: Image.asset(
                                'assets/images/assets_img.png',
                                height: 60,
                                width: 60,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 4,
                      right: 8,
                      child: Container(
                        height: 38,
                        width: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F405A),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/assets_rotate.png',
                            height: 18,
                            width: 18,
                            color: Colors.white,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.refresh_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            // Gender Toggle Row matching screenshot
            Row(
              children: [
                Expanded(
                  child: _buildGenderButton(
                    label: 'Male',
                    icon: Icons.male,
                    isSelected: _selectedGender == 'Male',
                    onTap: () => setState(() => _selectedGender = 'Male'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildGenderButton(
                    label: 'Female',
                    icon: Icons.female,
                    isSelected: _selectedGender == 'Female',
                    onTap: () => setState(() => _selectedGender = 'Female'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Name Field with Underline
            TextFormField(
              controller: _nameController,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E2229),
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.only(bottom: 12, top: 4),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF2F405A), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 28),
            // Phone Field with continuous full-width underline matching screenshot
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E2229),
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.only(bottom: 12, top: 4),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF2F405A), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 36),
            // Solid Navy Save Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F405A),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  final navigator = Navigator.of(context);
                  AuthService.updateProfile(
                    name: _nameController.text.trim(),
                    phone: _phoneController.text.trim(),
                    gender: _selectedGender,
                    photoBytes: _webImageBytes,
                    photoPath: _pickedImageFile?.path,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile updated successfully'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                  Future.delayed(const Duration(milliseconds: 1000), () {
                    if (!mounted) return;
                    if (navigator.canPop()) {
                      navigator.pop();
                    } else {
                      navigator.pushReplacementNamed(
                        AppRoutes.mainNav,
                        arguments: 3,
                      );
                    }
                  });
                },
                child: const Text(
                  'Save',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 170),
          ],
        ),
      ),
      bottomNavigationBar: const NbseBottomNavBar(
        currentIndex: 3,
      ),
    );
  }

  Widget _buildGenderButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2F405A) : const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? Colors.white : const Color(0xFF1E2229),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF1E2229),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
