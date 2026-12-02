import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Data model representing a non-teaching staff entry in Form 6B.
class NonTeachingStaffData {
  String fullName;
  String qualification;
  String serviceLength;
  String natureOfWork;
  String phone;

  NonTeachingStaffData({
    required this.fullName,
    required this.qualification,
    required this.serviceLength,
    required this.natureOfWork,
    required this.phone,
  });
}

/// Form 6B Non-Teaching Staff Submission Screen matching official screenshots.
class Form6BScreen extends StatefulWidget {
  const Form6BScreen({super.key});

  @override
  State<Form6BScreen> createState() => _Form6BScreenState();
}

class _Form6BScreenState extends State<Form6BScreen> {
  late List<NonTeachingStaffData> _staffList;
  bool _isConfirmed = false;
  bool _isSubmitted = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeStaff();
    _loadFirebaseForm6B();
  }

  Future<void> _loadFirebaseForm6B() async {
    if (!FirebaseService.isAvailable) return;
    final user = AuthService.currentUser;
    try {
      var doc = await FirebaseService.fetchForm6(
        'form6B_2026',
        user.schoolCode,
        schoolName: user.school,
      );
      doc ??= await FirebaseService.fetchForm6(
        'form6B',
        user.schoolCode,
        schoolName: user.school,
      );
      if (!mounted) return;
      final workers = doc?['workers'];
      if (doc != null && workers is List && workers.isNotEmpty) {
        setState(() {
          _staffList = workers.map((w) {
            final map = Map<String, dynamic>.from(w as Map);
            return NonTeachingStaffData(
              fullName: map['name']?.toString() ?? '',
              qualification: map['qualification']?.toString() ?? '',
              serviceLength: map['serviceLength']?.toString() ?? '0',
              natureOfWork: map['workNature']?.toString() ?? '',
              phone: map['phone']?.toString() ?? '',
            );
          }).toList();
          _isSubmitted = (doc?['status']?.toString() ?? '').isNotEmpty;
        });
      } else {
        setState(() {
          _staffList = [
            NonTeachingStaffData(
              fullName: '',
              qualification: '',
              serviceLength: '0',
              natureOfWork: '',
              phone: '',
            ),
          ];
          _isSubmitted = false;
        });
      }
    } catch (_) {}
  }

  void _initializeStaff() {
    _staffList = [
      NonTeachingStaffData(
        fullName: 'Nothure neikha',
        qualification: 'B.com',
        serviceLength: '5',
        natureOfWork: 'Accountant /office asst',
        phone: '8974694928',
      ),
      NonTeachingStaffData(
        fullName: 'Zevichonu kikhi',
        qualification: 'Class-8',
        serviceLength: '10',
        natureOfWork: 'Peon',
        phone: '9612326066',
      ),
    ];
  }

  void _addStaff() {
    setState(() {
      _staffList.add(
        NonTeachingStaffData(
          fullName: '',
          qualification: '',
          serviceLength: '0',
          natureOfWork: '',
          phone: '',
        ),
      );
    });
  }

  void _removeStaffAt(int index) {
    if (_staffList.length > 1) {
      final removed = _staffList[index];
      setState(() {
        _staffList.removeAt(index);
      });
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('${removed.fullName.isNotEmpty ? removed.fullName : "Staff entry"} removed'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: () {
              setState(() {
                _staffList.insert(index, removed);
              });
            },
          ),
          duration: const Duration(milliseconds: 3000),
        ),
      );
    }
  }

  void _removeLastStaff() {
    if (_staffList.length > 1) {
      _removeStaffAt(_staffList.length - 1);
    }
  }

  Future<void> _submitForm() async {
    setState(() {
      _isSubmitting = true;
    });

    if (FirebaseService.isAvailable) {
      final user = AuthService.currentUser;
      await FirebaseService.submitForm6('form6B_2026', user.schoolCode, {
        'date_marked': FirebaseService.formatOrdinalDate(DateTime.now()),
        'district': user.district,
        'schoolID': user.schoolCode,
        'schoolName': user.school,
        'status': 'Pending',
        'workers': _staffList
            .map((s) => {
                  'name': s.fullName,
                  'phone': int.tryParse(s.phone.trim()) ?? s.phone.trim(),
                  'qualification': s.qualification,
                  'serviceLength': int.tryParse(s.serviceLength.trim()) ?? 0,
                  'workNature': s.natureOfWork,
                })
            .toList(),
      });
    } else {
      await Future.delayed(const Duration(milliseconds: 1200));
    }

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _isSubmitted = true;
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Form 6B submitted successfully for review'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: Stack(
        children: [
          // Solid Navy underlay for the entire top header region to eliminate any subpixel white line/seam
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 380,
            child: Container(color: const Color(0xFF2F405A)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Navy Branding Bar (Pinned / Fixed at the top)
              Container(
                color: const Color(0xFF2F405A),
                padding: EdgeInsets.only(
                  top: topPadding > 0 ? topPadding + 10 : 36,
                  left: 20,
                  right: 20,
                  bottom: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/assets_gon_logo_white.png',
                          height: 44,
                          width: 44,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.school_outlined,
                            size: 38,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'NBSE',
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                color: Colors.white,
                                height: 1.05,
                              ),
                            ),
                            Text(
                              'CONNECT',
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 1.5,
                                color: Colors.white,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ClipOval(
                      child: Image.asset(
                        'assets/images/assets_gon_logo.png',
                        height: 44,
                        width: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable Body (Title banner + Content scroll together!)
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Navy Title Banner (Scrolls with the content!)
                    Container(
                      color: const Color(0xFF2F405A),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                                right: 20,
                                top: 10,
                                bottom: 22,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Form 6B',
                                    style: TextStyle(
                                      fontFamily: 'Lato',
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    AuthService.currentUser.schoolWithCode,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Rounded transition into white sheet
                            Container(
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // White Content Area
                    Container(
                      color: Colors.white,
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height - 200,
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Section Header Row: "Non-Teaching Staff" + Stepper (when editing)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Non-Teaching Staff',
                            style: TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          if (!_isSubmitted)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Minus Button
                                InkWell(
                                  onTap: _staffList.length > 1 ? _removeLastStaff : null,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _staffList.length > 1
                                          ? const Color(0xFF2F405A)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                    child: Icon(
                                      Icons.remove,
                                      size: 16,
                                      color: _staffList.length > 1 ? Colors.white : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Count Display
                                Text(
                                  '${_staffList.length}',
                                  style: const TextStyle(
                                    fontFamily: 'Lato',
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Plus Button
                                InkWell(
                                  onTap: _addStaff,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF2F405A),
                                    ),
                                    child: const Icon(
                                      Icons.add,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // List of Staff Forms
                      for (int i = 0; i < _staffList.length; i++) ...[
                        _buildStaffCard(_staffList[i], i),
                        if (i < _staffList.length - 1) ...[
                          const SizedBox(height: 18),
                          _buildDashedLine(),
                          const SizedBox(height: 18),
                        ],
                      ],

                      const SizedBox(height: 24),

                      // Bottom Submission / Edit Section (Screenshots 1 - 4)
                      if (!_isSubmitted) ...[
                        // Confirmation Checkbox Row
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isConfirmed = !_isConfirmed;
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: _isConfirmed
                                        ? const Color(0xFF1DB18D)
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF1DB18D),
                                      width: 2.0,
                                    ),
                                  ),
                                  child: _isConfirmed
                                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'I confirm that all the mentioned non-teaching staff are part of the school as of 28th November, 2026',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF1E293B),
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Submit Button (Grey/Disabled when unchecked, Teal/Active when checked)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isConfirmed ? _submitForm : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1DB18D),
                              disabledBackgroundColor: const Color(0xFFEEEEEE),
                              disabledForegroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Submit Form 6B',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _isConfirmed ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Submitted State (Screenshot 1)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isSubmitted = false;
                                _isConfirmed = false;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2F405A),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Edit Submitted Form 6B',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Under-Review Yellow Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF9C3),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFDE047)),
                          ),
                          child: const Center(
                            child: Text(
                              'Your Form 6B Submission is under-review',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF854D0E),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

          // Loading Overlay with 5-dot spinner
          if (_isSubmitting)
            Container(
              color: Colors.black.withValues(alpha: 0.55),
              child: Center(
                child: Image.asset(
                  'assets/images/assets_loader.gif',
                  width: 140,
                  height: 140,
                  fit: BoxFit.contain,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NbseBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          MainNavigationController.switchTab(context, index);
        },
      ),
    );
  }

  Widget _buildStaffCard(NonTeachingStaffData staff, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_isSubmitted) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Staff #${index + 1}',
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                ),
              ),
              if (_staffList.length > 1)
                InkWell(
                  onTap: () => _removeStaffAt(index),
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: Color(0xFFB84554),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Remove',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFB84554),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        // Full Name Field
        _buildFieldLabel('Full Name *'),
        const SizedBox(height: 6),
        _buildInputField(
          initialValue: staff.fullName,
          hintText: 'Enter Full Name',
          onChanged: (val) => staff.fullName = val,
        ),
        const SizedBox(height: 14),

        // Row 1: Highest Qualification & Length of Service
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Highest Qualification *'),
                  const SizedBox(height: 6),
                  _buildInputField(
                    initialValue: staff.qualification,
                    hintText: 'Qualification',
                    onChanged: (val) => staff.qualification = val,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Length of Service *'),
                  const SizedBox(height: 6),
                  _buildInputField(
                    initialValue: staff.serviceLength,
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    onChanged: (val) => staff.serviceLength = val,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Row 2: Nature of Work & Phone Number
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Nature of Work *'),
                  const SizedBox(height: 6),
                  _buildInputField(
                    initialValue: staff.natureOfWork,
                    hintText: 'Nature of Work',
                    onChanged: (val) => staff.natureOfWork = val,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Phone Number *'),
                  const SizedBox(height: 6),
                  _buildInputField(
                    initialValue: staff.phone,
                    hintText: 'Phone Number',
                    keyboardType: TextInputType.phone,
                    onChanged: (val) => staff.phone = val,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1E293B),
      ),
    );
  }

  Widget _buildInputField({
    required String initialValue,
    required String hintText,
    required ValueChanged<String> onChanged,
    TextInputType keyboardType = TextInputType.text,
  }) {
    if (_isSubmitted) {
      // Read-only container matching Screenshot 1
      return Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          initialValue.isNotEmpty ? initialValue : hintText,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: initialValue.isNotEmpty
                ? const Color(0xFF1E293B)
                : const Color(0xFF9CA3AF),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    // Editable text field matching Screenshots 2, 3, 4
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: Color(0xFF1E293B),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          color: Color(0xFF9CA3AF),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1DB18D), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDashedLine() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 4.0;
        const dashSpace = 3.0;
        final count = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(count, (_) {
            return const SizedBox(
              width: dashWidth,
              height: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Color(0xFF94A3B8)),
              ),
            );
          }),
        );
      },
    );
  }
}
