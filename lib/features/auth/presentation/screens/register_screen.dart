import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/utils/image_permission_helper.dart';
import '../../../../core/widgets/nbse_dropdown_field.dart';
import '../../../../core/widgets/nbse_top_header.dart';

/// Exact Create Account screen matching user uploaded reference media_1795519806749_82783584.jpg
/// and dropdown menu media_1795519812127_6d9b855e.png.
/// Fully edge-to-edge with unified full-page scrolling.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  String _gender = 'Male';
  String _selectedRole = 'Teacher';
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _profileImageBytes;

  final List<String> _roleOptions = [
    'Teacher',
    'Principal / Headmaster / Headmistress',
    'Vice Principal / Assistant Headmaster',
    'Center Superintendent / Assignee',
    'NBSE Officer',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _showImagePickerSheet() async {
    final file = await ImagePermissionHelper.requestAccessAndPickImage(context);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _profileImageBytes = bytes;
      });
    }
  }

  Future<void> _onRegister() async {
    if (_isLoading) return;
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    final error = await AuthService.registerWithFirebase(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      phone: _phoneController.text,
      gender: _gender,
      role: _selectedRole,
      photoBytes: _profileImageBytes,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error == null) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.addExperience);
    } else {
      setState(() => _errorMessage = error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2F405A),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const NbseTopHeader(showBackButton: true),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),
                        padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 24.0, bottom: 48.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Create Account',
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E2229),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Make sure you have access to the entered Email\nID / Phone Number.',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // IMG Avatar Placeholder / Selected Photo
                            Center(
                              child: GestureDetector(
                                onTap: _showImagePickerSheet,
                                child: Container(
                                  height: 120,
                                  width: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                                  ),
                                  child: ClipOval(
                                    child: _profileImageBytes != null
                                        ? Image.memory(
                                            _profileImageBytes!,
                                            height: 120,
                                            width: 120,
                                            fit: BoxFit.cover,
                                          )
                                        : Center(
                                            child: Image.asset(
                                              'assets/images/assets_img.png',
                                              height: 56,
                                              width: 56,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            // Gender Selector
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 44,
                                    child: ElevatedButton(
                                      onPressed: () => setState(() => _gender = 'Male'),
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: _gender == 'Male'
                                            ? const Color(0xFF2F405A)
                                            : const Color(0xFFEAEAEA),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.male,
                                            size: 20,
                                            color: _gender == 'Male'
                                                ? Colors.white
                                                : const Color(0xFF2F405A),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Male',
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: _gender == 'Male'
                                                  ? Colors.white
                                                  : const Color(0xFF2F405A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: SizedBox(
                                    height: 44,
                                    child: ElevatedButton(
                                      onPressed: () => setState(() => _gender = 'Female'),
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: _gender == 'Female'
                                            ? const Color(0xFF2F405A)
                                            : const Color(0xFFEAEAEA),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.female,
                                            size: 20,
                                            color: _gender == 'Female'
                                                ? Colors.white
                                                : const Color(0xFF2F405A),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Female',
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: _gender == 'Female'
                                                  ? Colors.white
                                                  : const Color(0xFF2F405A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Full Name Field
                            TextFormField(
                              controller: _nameController,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E2229),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Full Name',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  color: Color(0xFF9E9E9E),
                                  fontWeight: FontWeight.bold,
                                ),
                                filled: false,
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
                            // Email ID Field
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E2229),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Email ID',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  color: Color(0xFF9E9E9E),
                                  fontWeight: FontWeight.bold,
                                ),
                                filled: false,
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
                            // Password Field
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E2229),
                              ),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  color: Color(0xFF9E9E9E),
                                  fontWeight: FontWeight.bold,
                                ),
                                filled: false,
                                isDense: true,
                                contentPadding: const EdgeInsets.only(bottom: 12, top: 4),
                                suffixIconConstraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                suffixIcon: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: const Color(0xFF9E9E9E),
                                    size: 22,
                                  ),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                                border: const UnderlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                                ),
                                enabledBorder: const UnderlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                                ),
                                focusedBorder: const UnderlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFF2F405A), width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            // Role Dropdown (with exact popup menu matching Image 3 & 4)
                            NbseDropdownField(
                              value: _selectedRole,
                              items: _roleOptions,
                              onChanged: (val) => setState(() => _selectedRole = val),
                            ),
                            const SizedBox(height: 16),
                            // Phone Number Field
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                color: Color(0xFF1E293B),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Phone Number',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15,
                                  color: Color(0xFF9E9E9E),
                                  fontWeight: FontWeight.w500,
                                ),
                                prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
                                prefixIcon: Padding(
                                  padding: EdgeInsets.only(right: 6, top: 2),
                                  child: Text(
                                    '+91 | ',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                ),
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(vertical: 14),
                                border: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                                ),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFF2F405A), width: 1.8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Disclaimer Text
                            const Center(
                              child: Text.rich(
                                TextSpan(
                                  text: 'By registering, you agree to the ',
                                  children: [
                                    TextSpan(
                                      text: 'Terms & Privacy Policy\n',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E2229),
                                      ),
                                    ),
                                    TextSpan(text: 'of NBSE, Government of Nagaland'),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11.5,
                                  color: Color(0xFF6B7280),
                                  height: 1.45,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            if (_errorMessage != null) ...[
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12.5,
                                  color: Color(0xFFE53935),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            // Register Button
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _onRegister,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2F405A),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Register',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 60),
                          ],
                        ),
                      ),
                    ),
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
