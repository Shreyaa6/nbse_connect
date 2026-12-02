import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../colleagues/presentation/screens/colleagues_screen.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Form 6D Teaching Staff (Class 11 & 12) Screen matching official screenshots
/// (`Form 6D` expandable cards, `Edit Submitted Form 6D`, `Submit Form 6D`,
/// and empty-state illustration when no Class 11-12 teachers exist).
class Form6DScreen extends StatefulWidget {
  const Form6DScreen({super.key});

  @override
  State<Form6DScreen> createState() => _Form6DScreenState();
}

class _Form6DScreenState extends State<Form6DScreen> {
  final Set<String> _expandedIds = {};
  List<ColleagueData> _faculties = [];
  final Map<String, Map<String, dynamic>> _rawTeacherDocs = {};
  bool _isConfirmed = false;
  bool _isSubmitted = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadFirebaseForm6D();
  }

  ColleagueData _mapTeacherDoc(Map<String, dynamic> d) {
    final currentUser = AuthService.currentUser;
    final expRaw = d['experiance']?.toString() ?? '';
    final exp = expRaw.isNotEmpty ? '$expRaw Years' : '0 Years';
    final subjects = <String>[];
    void addClassSubjects(String key, String label) {
      final val = d[key];
      if (val is List) {
        for (final s in val) {
          if (s.toString().isNotEmpty) subjects.add('$label ($s)');
        }
      } else if (val is String && val.isNotEmpty) {
        subjects.add('$label ($val)');
      }
    }

    addClassSubjects('class11Subject', 'Class 11');
    addClassSubjects('class12Subject', 'Class 12');

    final uid = d['userID'] as String? ?? d['id'] as String? ?? '';
    if (uid.isNotEmpty) {
      _rawTeacherDocs[uid] = Map<String, dynamic>.from(d);
    }
    return ColleagueData(
      id: uid,
      name: d['fullName'] as String? ?? 'Staff',
      role: d['type'] as String? ?? 'Teacher',
      experience: exp,
      qualification: d['qualification'] as String? ?? '',
      subjects: subjects,
      imagePath: d['dataset'] as String? ?? '',
      isCurrentUser: uid == currentUser.id ||
          (d['email'] as String? ?? '').toLowerCase() ==
              currentUser.email.toLowerCase(),
      isVerified: d['isActive'] as bool? ?? true,
    );
  }

  Future<void> _loadFirebaseForm6D() async {
    if (!FirebaseService.isAvailable) return;
    final user = AuthService.currentUser;
    try {
      var doc = await FirebaseService.fetchForm6(
        'form6D_2026',
        user.schoolCode,
        schoolName: user.school,
      );
      doc ??= await FirebaseService.fetchForm6(
        'form6D',
        user.schoolCode,
        schoolName: user.school,
      );
      if (!mounted) return;
      if (doc != null && doc['teachers'] is List) {
        final list = (doc['teachers'] as List)
            .map((t) => _mapTeacherDoc(Map<String, dynamic>.from(t as Map)))
            .toList();
        setState(() {
          _faculties = list;
          _isSubmitted = (doc?['status']?.toString() ?? '').isNotEmpty;
        });
        return;
      }

      final staffDocs = await FirebaseService.fetchColleagues(
        user.schoolCode,
        schoolName: user.school,
      );
      if (!mounted) return;
      final hsStaff = staffDocs
          .where((d) => d['isClass11'] == true || d['isClass12'] == true)
          .map(_mapTeacherDoc)
          .toList();
      setState(() {
        _faculties = hsStaff;
        _isSubmitted = false;
      });
    } catch (_) {}
  }

  Future<void> _submitForm6D() async {
    if (_isSubmitting || !_isConfirmed) return;
    setState(() => _isSubmitting = true);
    if (FirebaseService.isAvailable) {
      final user = AuthService.currentUser;
      await FirebaseService.submitForm6('form6D_2026', user.schoolCode, {
        'date_marked': FirebaseService.formatOrdinalDate(DateTime.now()),
        'district': user.district,
        'schoolID': user.schoolCode,
        'schoolName': user.school,
        'status': 'Pending',
        'teachers': _faculties
            .map((f) => {
                  ...(_rawTeacherDocs[f.id] ?? <String, dynamic>{}),
                  'userID': f.id,
                  'fullName': f.name,
                  'type': f.role,
                  'dataset': f.imagePath,
                  'isActive': f.isVerified,
                  'schoolID': user.schoolCode,
                  'schoolName': user.school,
                  'district': user.district,
                })
            .toList(),
      }).catchError((_) {});
    }
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isSubmitted = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form 6D submitted successfully for review'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final todayStr = FirebaseService.formatOrdinalDate(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: Stack(
        children: [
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
              // Pinned Top Navy Branding Bar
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

              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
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
                              bottom: 24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Form 6D',
                                  style: TextStyle(
                                    fontFamily: 'Lato',
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AuthService.currentUser.schoolWithCode,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(28),
                                topRight: Radius.circular(28),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Teaching Faculties',
                            style: TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E2229),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Dashed Notification Banner
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5EEF9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: CustomPaint(
                              painter: _DashedBorderPainter(
                                color: const Color(0xFF6B7280),
                                strokeWidth: 1.0,
                                dashWidth: 4.5,
                                dashSpace: 3.5,
                                borderRadius: 10.0,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.notifications_none_rounded,
                                      size: 26,
                                      color: Color(0xFF1E293B),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Form 6D will only list faculties who are teaching in Class 11 and 12',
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
                          ),
                          const SizedBox(height: 18),

                          if (_faculties.isEmpty) ...[
                            Center(
                              child: Image.asset(
                                'assets/images/assets_empty.gif',
                                width: 270,
                                height: 270,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ] else ...[
                            ..._faculties.map(_buildFacultyCard),
                            const SizedBox(height: 10),
                            if (_isSubmitted) ...[
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2F405A),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isSubmitted = false;
                                      _isConfirmed = false;
                                    });
                                  },
                                  child: const Text(
                                    'Edit Submitted Form 6D',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF7DC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFE5C14D)),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Your Form 6D Submission is under-review',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFB5850B),
                                    ),
                                  ),
                                ),
                              ),
                            ] else ...[
                              InkWell(
                                onTap: () => setState(() => _isConfirmed = !_isConfirmed),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _isConfirmed
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: const Color(0xFF1CB482),
                                      size: 24,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'I confirm that all the mentioned faculties are part of the school as of $todayStr',
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 13,
                                          color: Color(0xFF1E2229),
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _isConfirmed
                                        ? const Color(0xFF2F405A)
                                        : const Color(0xFFE5E7EB),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: (_isConfirmed && !_isSubmitting) ? _submitForm6D : null,
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'Submit Form 6D',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: _isConfirmed ? Colors.white : const Color(0xFF1E2229),
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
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

  Widget _buildFacultyCard(ColleagueData staff) {
    final isExpanded = _expandedIds.contains(staff.id);
    final badgeColor = staff.isVerified ? const Color(0xFF1CB482) : const Color(0xFFD99B26);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedIds.remove(staff.id);
                } else {
                  _expandedIds.add(staff.id);
                }
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: badgeColor, width: 1.5),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.5),
                          child: staff.imagePath.startsWith('http')
                              ? Image.network(
                                  staff.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    child: const Icon(Icons.person, color: AppColors.primary, size: 30),
                                  ),
                                )
                              : Image.asset(
                                  staff.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    child: const Icon(Icons.person, color: AppColors.primary, size: 30),
                                  ),
                                ),
                        ),
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: badgeColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(Icons.check, color: Colors.white, size: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          staff.name,
                          style: const TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F2942),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          staff.role,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_double_arrow_up_rounded
                        : Icons.keyboard_double_arrow_down_rounded,
                    color: const Color(0xFF0F2942),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 19, color: Color(0xFF1E2229)),
                      const SizedBox(width: 10),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: Color(0xFF1E2229)),
                          children: [
                            const TextSpan(text: 'Experience: '),
                            TextSpan(text: staff.experience, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.school_outlined, size: 19, color: Color(0xFF1E2229)),
                      const SizedBox(width: 10),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: Color(0xFF1E2229)),
                          children: [
                            const TextSpan(text: 'Qualification: '),
                            TextSpan(text: staff.qualification, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (staff.subjects.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Subjects Teaching',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...staff.subjects.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• $s',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13.5,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (!_isSubmitted) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                staff.isVerified = !staff.isVerified;
                              });
                            },
                            icon: Icon(
                              staff.isVerified ? Icons.cancel_outlined : Icons.check_circle_outline,
                              size: 18,
                              color: staff.isVerified ? const Color(0xFFD4A017) : const Color(0xFF1CB482),
                            ),
                            label: Text(
                              staff.isVerified ? 'Deactivate' : 'Verify',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: staff.isVerified ? const Color(0xFFD4A017) : const Color(0xFF1CB482),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: staff.isVerified ? const Color(0xFFD4A017) : const Color(0xFF1CB482),
                              ),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _faculties.removeWhere((f) => f.id == staff.id);
                              });
                            },
                            icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFDC2626)),
                            label: const Text(
                              'Remove',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFDC2626)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom painter for rounded dashed border.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashSpace,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(strokeWidth / 2, strokeWidth / 2, size.width - strokeWidth, size.height - strokeWidth),
        Radius.circular(borderRadius),
      ));

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double nextDistance = distance + dashWidth;
        final extractPath = metric.extractPath(
          distance,
          nextDistance > metric.length ? metric.length : nextDistance,
        );
        canvas.drawPath(extractPath, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
