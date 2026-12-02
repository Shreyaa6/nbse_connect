import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Data entry model for class-wise student statistics in Form 6C.
class ClassStudentEntry {
  final String className;
  final TextEditingController boysController;
  final TextEditingController girlsController;
  final TextEditingController sectionsController;

  ClassStudentEntry({
    required this.className,
    required int initialBoys,
    required int initialGirls,
    required int initialSections,
  })  : boysController = TextEditingController(text: initialBoys.toString()),
        girlsController = TextEditingController(text: initialGirls.toString()),
        sectionsController = TextEditingController(text: initialSections.toString());

  int get boys => int.tryParse(boysController.text.trim()) ?? 0;
  int get girls => int.tryParse(girlsController.text.trim()) ?? 0;
  int get sections => int.tryParse(sectionsController.text.trim()) ?? 0;

  void dispose() {
    boysController.dispose();
    girlsController.dispose();
    sectionsController.dispose();
  }
}

/// Form 6C Students Screen (supports both Upto Class X and Class XI & XII).
class Form6CScreen extends StatefulWidget {
  final bool isHigherSecondary;

  const Form6CScreen({super.key, this.isHigherSecondary = false});

  @override
  State<Form6CScreen> createState() => _Form6CScreenState();
}

class _Form6CScreenState extends State<Form6CScreen> {
  late final List<ClassStudentEntry> _classList;
  bool _isConfirmed = false;
  bool _isSubmitted = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeClasses();
    _loadFirebaseForm6C();
  }

  Future<void> _loadFirebaseForm6C() async {
    if (!FirebaseService.isAvailable) return;
    final user = AuthService.currentUser;
    final collection = widget.isHigherSecondary ? 'form6E_2026' : 'form6C_2026';
    try {
      var doc = await FirebaseService.fetchForm6(
        collection,
        user.schoolCode,
        schoolName: user.school,
      );
      if (doc == null && !widget.isHigherSecondary) {
        doc = await FirebaseService.fetchForm6(
          'form6C',
          user.schoolCode,
          schoolName: user.school,
        );
      }
      if (!mounted) return;
      final students = doc?['students'];
      if (doc != null && students is List && students.isNotEmpty) {
        for (final entry in _classList) {
          final match = students.cast<Map?>().firstWhere(
                (s) => s?['standard'] == entry.className,
                orElse: () => null,
              );
          if (match != null) {
            entry.boysController.text = (match['boys'] ?? 0).toString();
            entry.girlsController.text = (match['girls'] ?? 0).toString();
            entry.sectionsController.text = (match['sections'] ?? 0).toString();
          }
        }
        setState(() {
          _isSubmitted = (doc?['status']?.toString() ?? '').isNotEmpty;
        });
      } else {
        for (final entry in _classList) {
          entry.boysController.text = '0';
          entry.girlsController.text = '0';
          entry.sectionsController.text = '0';
        }
        setState(() {
          _isSubmitted = false;
        });
      }
    } catch (_) {}
  }

  void _initializeClasses() {
    if (widget.isHigherSecondary) {
      _classList = [
        ClassStudentEntry(className: 'Class 11 (Arts)', initialBoys: 0, initialGirls: 0, initialSections: 0),
        ClassStudentEntry(className: 'Class 11 (Science)', initialBoys: 0, initialGirls: 0, initialSections: 0),
        ClassStudentEntry(className: 'Class 11 (Commerce)', initialBoys: 0, initialGirls: 0, initialSections: 0),
        ClassStudentEntry(className: 'Class 12 (Arts)', initialBoys: 0, initialGirls: 0, initialSections: 0),
        ClassStudentEntry(className: 'Class 12 (Science)', initialBoys: 0, initialGirls: 0, initialSections: 0),
        ClassStudentEntry(className: 'Class 12 (Commerce)', initialBoys: 0, initialGirls: 0, initialSections: 0),
      ];
    } else {
      _classList = [
        ClassStudentEntry(className: 'Pre-Primary', initialBoys: 23, initialGirls: 18, initialSections: 1),
        ClassStudentEntry(className: 'Class 1', initialBoys: 8, initialGirls: 13, initialSections: 1),
        ClassStudentEntry(className: 'Class 2', initialBoys: 7, initialGirls: 14, initialSections: 1),
        ClassStudentEntry(className: 'Class 3', initialBoys: 10, initialGirls: 9, initialSections: 1),
        ClassStudentEntry(className: 'Class 4', initialBoys: 8, initialGirls: 7, initialSections: 1),
        ClassStudentEntry(className: 'Class 5', initialBoys: 13, initialGirls: 7, initialSections: 1),
        ClassStudentEntry(className: 'Class 6', initialBoys: 13, initialGirls: 10, initialSections: 1),
        ClassStudentEntry(className: 'Class 7', initialBoys: 7, initialGirls: 7, initialSections: 1),
        ClassStudentEntry(className: 'Class 8', initialBoys: 9, initialGirls: 3, initialSections: 1),
        ClassStudentEntry(className: 'Class 9', initialBoys: 11, initialGirls: 10, initialSections: 1),
        ClassStudentEntry(className: 'Class 10', initialBoys: 8, initialGirls: 8, initialSections: 1),
      ];
    }
  }

  @override
  void dispose() {
    for (final entry in _classList) {
      entry.dispose();
    }
    super.dispose();
  }

  int get _totalBoys => _classList.fold(0, (sum, item) => sum + item.boys);
  int get _totalGirls => _classList.fold(0, (sum, item) => sum + item.girls);
  int get _totalSections => _classList.fold(0, (sum, item) => sum + item.sections);

  Future<void> _submitForm() async {
    setState(() {
      _isSubmitting = true;
    });

    if (FirebaseService.isAvailable) {
      final user = AuthService.currentUser;
      final collection = widget.isHigherSecondary ? 'form6E_2026' : 'form6C_2026';
      await FirebaseService.submitForm6(collection, user.schoolCode, {
        'date_marked': FirebaseService.formatOrdinalDate(DateTime.now()),
        'district': user.district,
        'schoolID': user.schoolCode,
        'schoolName': user.school,
        'status': 'Pending',
        'students': _classList
            .map((c) => {
                  'boys': c.boys,
                  'girls': c.girls,
                  'sections': c.sections,
                  'standard': c.className,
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
        SnackBar(
          content: Text(
            widget.isHigherSecondary
                ? 'Form 6C (Class 11 & 12) submitted successfully for review'
                : 'Form 6C submitted successfully for review',
          ),
          duration: const Duration(seconds: 2),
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
                                    'Form 6C',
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
                          // List of 11 Classes
                          for (int i = 0; i < _classList.length; i++) ...[
                            _buildClassRow(_classList[i]),
                            if (i < _classList.length - 1) ...[
                              const SizedBox(height: 18),
                              _buildDashedLine(),
                              const SizedBox(height: 18),
                            ],
                          ],

                          const SizedBox(height: 26),

                          // Summary Totals Table
                          _buildTotalsTable(),

                          const SizedBox(height: 24),

                          // Bottom Submission / Edit Section (Screenshots 2 - 4)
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
                                        'I confirm that all the mentioned students are part of the school as of 28th November, 2026',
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
                                  widget.isHigherSecondary
                                      ? 'Submit Form 6C (Class 11 & 12)'
                                      : 'Submit Form 6C',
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
                            // Submitted State (Screenshot 2)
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
                                child: Text(
                                  widget.isHigherSecondary
                                      ? 'Edit Submitted Form 6C (Class 11 & 12)'
                                      : 'Edit Submitted Form 6C',
                                  style: const TextStyle(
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
                              child: Center(
                                child: Text(
                                  widget.isHigherSecondary
                                      ? 'Your Form 6C (Class 11 & 12) Submission is under-review'
                                      : 'Your Form 6C Submission is under-review',
                                  style: const TextStyle(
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

  Widget _buildClassRow(ClassStudentEntry entry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.className,
          style: const TextStyle(
            fontFamily: 'Lato',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // Boys Field
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Boys *'),
                  const SizedBox(height: 6),
                  _buildNumberInputField(
                    controller: entry.boysController,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Girls Field
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Girls *'),
                  const SizedBox(height: 6),
                  _buildNumberInputField(
                    controller: entry.girlsController,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Sections Field
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('Sections *'),
                  const SizedBox(height: 6),
                  _buildNumberInputField(
                    controller: entry.sectionsController,
                    onChanged: (_) => setState(() {}),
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

  Widget _buildNumberInputField({
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    if (_isSubmitted) {
      // Read-only container matching Screenshots 1 & 2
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
          controller.text.isNotEmpty ? controller.text : '0',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    // Editable text field matching Screenshots 3 & 4
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      onChanged: onChanged,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: Color(0xFF1E293B),
      ),
      decoration: InputDecoration(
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

  Widget _buildTotalsTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF94A3B8), width: 1.0),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1),
        },
        border: TableBorder.all(
          color: const Color(0xFF94A3B8),
          width: 1.0,
        ),
        children: [
          const TableRow(
            decoration: BoxDecoration(
              color: Color(0xFFDDE1E8),
            ),
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Total Boys',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Total Girls',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Total Sections',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          TableRow(
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  '$_totalBoys',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  '$_totalGirls',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  '$_totalSections',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
        ],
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
