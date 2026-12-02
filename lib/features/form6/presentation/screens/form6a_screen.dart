import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../colleagues/presentation/screens/colleagues_screen.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Form 6A Teaching Faculties Submission Screen matching Screenshots 2, 4-12.
class Form6AScreen extends StatefulWidget {
  const Form6AScreen({super.key});

  @override
  State<Form6AScreen> createState() => _Form6AScreenState();
}

class _Form6AScreenState extends State<Form6AScreen> {
  final Set<String> _expandedIds = {};
  late List<ColleagueData> _faculties;
  final Map<String, Map<String, dynamic>> _rawTeacherDocs = {};
  bool _isConfirmed = false;
  bool _isSubmitted = true;
  bool _isSubmitting = false;
  Timer? _snackBarTimer;

  @override
  void initState() {
    super.initState();
    _initializeFaculties();
    _loadFirebaseForm6A();
  }

  ColleagueData _mapTeacherDoc(Map<String, dynamic> d) {
    final currentUser = AuthService.currentUser;
    final expRaw = d['experiance']?.toString() ?? '';
    final exp = expRaw.isNotEmpty ? '$expRaw Years' : '0 Years';
    final subjects = <String>[];
    if (d['isPrePrimary'] == true) {
      subjects.add('Pre-Primary to Class 7');
    }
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

    addClassSubjects('class8Subject', 'Class 8');
    addClassSubjects('class9Subject', 'Class 9');
    addClassSubjects('class10Subject', 'Class 10');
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

  Future<void> _loadFirebaseForm6A() async {
    if (!FirebaseService.isAvailable) return;
    final user = AuthService.currentUser;
    try {
      var doc = await FirebaseService.fetchForm6(
        'form6A_2026',
        user.schoolCode,
        schoolName: user.school,
      );
      doc ??= await FirebaseService.fetchForm6(
        'form6A',
        user.schoolCode,
        schoolName: user.school,
      );
      if (!mounted) return;
      if (doc != null && doc['teachers'] is List) {
        final teachers = (doc['teachers'] as List)
            .map((t) => _mapTeacherDoc(Map<String, dynamic>.from(t as Map)))
            .toList();
        setState(() {
          _faculties = teachers;
          _isSubmitted = (doc?['status']?.toString() ?? '').isNotEmpty;
        });
        return;
      }

      // Fallback to `users` collection for this school if Form 6A hasn't been submitted yet.
      final staffDocs = await FirebaseService.fetchColleagues(
        user.schoolCode,
        schoolName: user.school,
      );
      if (!mounted) return;
      setState(() {
        _faculties = staffDocs.map(_mapTeacherDoc).toList();
        _isSubmitted = false;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _snackBarTimer?.cancel();
    super.dispose();
  }

  void _initializeFaculties() {
    final currentEmail = AuthService.currentUser.email;
    if (currentEmail.toLowerCase() == 'headmaster.demo@example.com') {
      _faculties = [
        ColleagueData(
          id: 'h1',
          name: 'Christy Tsopoe',
          role: 'Teacher',
          experience: '7 Years',
          qualification: 'M.A, B.Ed',
          subjects: ['Class 8 (English)', 'Class 9 (English)', 'Class 10 (English)'],
          imagePath: 'assets/images/staff_peteneino.png',
          isVerified: true,
        ),
        ColleagueData(id: 'h2', name: 'LIBENI K OVUNG', role: 'Teacher', experience: '10 Years', qualification: 'B.A, B.Ed', subjects: ['Class 9 (Social Sciences)'], imagePath: 'assets/images/staff_vitonu.png', isVerified: true),
        ColleagueData(id: 'h3', name: 'N Meribeni Ezung', role: 'Teacher', experience: '8 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (English)'], imagePath: 'assets/images/staff_lolenu.png', isVerified: true),
        ColleagueData(id: 'h4', name: 'MHAO SHITIRI', role: 'Teacher', experience: '12 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 8 (Mathematics)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(
          id: 'h5',
          name: 'R. CHIPENO MURRY',
          role: 'Principal / HM',
          experience: '28 Years',
          qualification: 'B.A., B.Ed.',
          subjects: [],
          imagePath: 'assets/images/chipeno_avatar.png',
          isCurrentUser: true,
          isVerified: true,
        ),
        ColleagueData(id: 'h6', name: 'David Murry', role: 'Teacher', experience: '9 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 9 (Science)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'h7', name: 'Abenthung Kithan', role: 'Teacher', experience: '6 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (Social Sciences)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'h8', name: 'W YANPONI KITHAN', role: 'Teacher', experience: '7 Years', qualification: 'B.A, B.Ed', subjects: ['Pre-Primary to Class 7'], imagePath: 'assets/images/staff_kelesenu.png', isVerified: true),
      ];
      return;
    }

    final isVithuto = currentEmail == 'vp.demo@example.com';

    _faculties = [
      ColleagueData(
        id: '1',
        name: 'Vithuto Rhetso',
        role: 'Vice Principal / Assistant HM',
        experience: '9 Years',
        qualification: 'MBA',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 9 (Book Keeping and Accountancy)',
          'Class 10 (Subject not specified)',
        ],
        imagePath: 'assets/images/vithuto_avatar.png',
        isCurrentUser: isVithuto,
        isVerified: true,
      ),
      ColleagueData(
        id: '2',
        name: 'Vitonu Neikha',
        role: 'Teacher',
        experience: '9 Years',
        qualification: 'M.Sc with B.Ed',
        subjects: [
          'Class 8 (Science)',
          'Class 9 (Environmental Education, Science)',
          'Class 10 (Environmental Education, Science)',
        ],
        imagePath: 'assets/images/staff_vitonu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '3',
        name: 'Vingore Neikha',
        role: 'Teacher',
        experience: '9 Years',
        qualification: 'MBA (Post graduate)',
        subjects: [
          'Class 8 (Mathematics)',
          'Class 9 (Mathematics)',
          'Class 10 (Mathematics)',
        ],
        imagePath: 'assets/images/staff_vingore.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '4',
        name: 'Peteneino Koza',
        role: 'Teacher',
        experience: '6 Years',
        qualification: 'M.A, B.Ed',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 8 (English)',
          'Class 9 (English)',
        ],
        imagePath: 'assets/images/staff_peteneino.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '5',
        name: 'Lolenu Koso',
        role: 'Teacher',
        experience: '7 Years',
        qualification: 'M.Sc, B.Ed',
        subjects: [
          'Class 8 (Science)',
          'Class 9 (Science)',
          'Class 10 (Science)',
        ],
        imagePath: 'assets/images/staff_lolenu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '6',
        name: 'Kelesenu Thapo',
        role: 'Teacher',
        experience: '5 Years',
        qualification: 'B.A, B.Ed',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 8 (Social Sciences)',
        ],
        imagePath: 'assets/images/staff_kelesenu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '7',
        name: 'Amhanu',
        role: 'Principal / HM',
        experience: '15 Years',
        qualification: 'M.A, M.Ed',
        subjects: [
          'Class 10 (Social Sciences)',
        ],
        imagePath: 'assets/images/staff_amhanu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '8',
        name: 'Hoketo Sachü',
        role: 'Teacher',
        experience: '8 Years',
        qualification: 'B.Sc, B.Ed',
        subjects: [
          'Class 8 (Mathematics)',
          'Class 9 (Mathematics)',
        ],
        imagePath: 'assets/images/staff_hoketo.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '9',
        name: 'Tepusüto Vitsu',
        role: 'Teacher',
        experience: '8 Years',
        qualification: 'M.Com, B.Ed',
        subjects: [
          'Class 9 (Book Keeping and Accountancy)',
          'Class 10 (Financial Literacy)',
        ],
        imagePath: 'assets/images/staff_tepusuto.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '10',
        name: 'VICHOZHO NEIKHA',
        role: 'Teacher',
        experience: '5 Years',
        qualification: 'B.P.Ed',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 8 (Physical and Health Education)',
        ],
        imagePath: 'assets/images/staff_vichozho.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '11',
        name: 'Keneidenü Koso',
        role: 'Teacher',
        experience: '6 Years',
        qualification: 'M.A (History)',
        subjects: [
          'Class 8 (Social Sciences)',
          'Class 9 (Social Sciences)',
        ],
        imagePath: 'assets/images/staff_keneidenu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '12',
        name: 'Novinu Koso',
        role: 'Teacher',
        experience: '8 Years',
        qualification: 'M.Sc (Mathematics)',
        subjects: [
          'Class 8 (Mathematics)',
          'Class 9 (Mathematics)',
        ],
        imagePath: 'assets/images/staff_novinu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '13',
        name: 'Seketonü Neikha',
        role: 'Teacher',
        experience: '4 Years',
        qualification: 'B.A, D.El.Ed',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 8 (English)',
        ],
        imagePath: 'assets/images/staff_seketonu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '14',
        name: 'Tosovinu Kiso',
        role: 'Teacher',
        experience: '0 Year',
        qualification: 'Graduate',
        subjects: [
          'Pre-Primary to Class 7',
        ],
        imagePath: 'assets/images/staff_tosovinu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '15',
        name: 'Semhanu Pucho',
        role: 'Teacher',
        experience: '6 Years',
        qualification: 'B.Sc, B.Ed',
        subjects: [
          'Class 8 (Science)',
          'Class 9 (Science)',
        ],
        imagePath: 'assets/images/staff_semhanu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '16',
        name: 'Rokolhusieno Kikhi',
        role: 'Teacher',
        experience: '25 Years',
        qualification: 'Class 10',
        subjects: [
          'Pre-Primary to Class 7',
        ],
        imagePath: 'assets/images/staff_rokolhusieno.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '17',
        name: 'Menusenu Kikhi',
        role: 'Teacher',
        experience: '5 Years',
        qualification: 'B.A (English)',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 8 (Alternative English)',
        ],
        imagePath: 'assets/images/staff_menusenu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
      ColleagueData(
        id: '18',
        name: 'Kikrosanu Kennao',
        role: 'Teacher',
        experience: '9 Years',
        qualification: 'Ratna',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 8 (Hindi)',
        ],
        imagePath: 'assets/images/staff_kikrosanu.png',
        isCurrentUser: false,
        isVerified: true,
      ),
    ];
  }

  void _toggleExpanded(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  void _toggleVerification(ColleagueData staff) {
    setState(() {
      staff.isVerified = !staff.isVerified;
    });
    final messenger = ScaffoldMessenger.of(context);
    _snackBarTimer?.cancel();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          staff.isVerified
              ? '${staff.name} verified successfully'
              : '${staff.name} deactivated',
        ),
        duration: const Duration(milliseconds: 2000),
      ),
    );
    _snackBarTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) {
        messenger.hideCurrentSnackBar();
      }
    });
  }

  void _removeStaff(ColleagueData staff) {
    final index = _faculties.indexOf(staff);
    setState(() {
      _faculties.removeAt(index);
      _expandedIds.remove(staff.id);
    });
    final messenger = ScaffoldMessenger.of(context);
    _snackBarTimer?.cancel();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${staff.name} removed',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            _snackBarTimer?.cancel();
            setState(() {
              _faculties.insert(index, staff);
            });
          },
        ),
        duration: const Duration(milliseconds: 3200),
      ),
    );
    _snackBarTimer = Timer(const Duration(milliseconds: 3200), () {
      if (mounted) {
        messenger.hideCurrentSnackBar();
      }
    });
  }

  Future<void> _submitForm() async {
    setState(() {
      _isSubmitting = true;
    });

    if (FirebaseService.isAvailable) {
      final user = AuthService.currentUser;
      await FirebaseService.submitForm6('form6A_2026', user.schoolCode, {
        'date_marked': FirebaseService.formatOrdinalDate(DateTime.now()),
        'district': user.district,
        'schoolID': user.schoolCode,
        'schoolName': user.school,
        'status': 'Pending',
        'teachers': _faculties
            .map((f) {
              final raw = _rawTeacherDocs[f.id] ?? <String, dynamic>{};
              return {
                ...raw,
                'userID': f.id,
                'fullName': f.name,
                'type': f.role,
                'experiance': raw['experiance'] ?? f.experience.replaceAll(' Years', ''),
                'qualification': raw['qualification'] ?? f.qualification,
                'dataset': f.imagePath,
                'isActive': f.isVerified,
                'schoolID': user.schoolCode,
                'schoolName': user.school,
                'district': user.district,
              };
            })
            .toList(),
      }).catchError((_) {});
    } else {
      // Simulate submission matching Screenshot 12 loader
      await Future.delayed(const Duration(milliseconds: 1400));
    }

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _isSubmitted = true;
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Form 6A submitted successfully for review'),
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
                                    'Form 6A',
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
                            // Smooth rounded top transition into content area
                            Container(
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF4F5F9),
                                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Teaching Faculties Area
                    Container(
                      color: const Color(0xFFF4F5F9),
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Teaching Faculties',
                            style: TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Faculties Cards
                          ..._faculties.map((staff) => _buildFacultyCard(staff)),

                          const SizedBox(height: 12),

                      // Submission / Edit Section (Screenshots 3, 4, 5)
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
                                    'I confirm that all the mentioned faculties are part of the school as of 27th November, 2026',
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
                              'Submit Form 6A',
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
                        // Submitted State (Screenshots 6 & 10)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isSubmitted = false;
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
                              'Edit Submitted Form 6A',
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
                              'Your Form 6A Submission is under-review',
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

          // Loading Overlay with 5-dot spinner (Screenshot 12)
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

  Widget _buildFacultyCard(ColleagueData staff) {
    final isExpanded = _expandedIds.contains(staff.id);
    final isVerified = staff.isVerified;
    final badgeColor = isVerified ? const Color(0xFF10B981) : const Color(0xFFDC2626);
    final badgeIcon = isVerified ? Icons.check : Icons.close;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          InkWell(
            onTap: () => _toggleExpanded(staff.id),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  // Avatar with Badge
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
                            shape: BoxShape.circle,
                            color: badgeColor,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Center(
                            child: Icon(badgeIcon, size: 11, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  // Name & Role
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
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          staff.role,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Trailing Chevron
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF2F405A),
                    size: 26,
                  ),
                ],
              ),
            ),
          ),

          // Expanded Content
          if (isExpanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Experience Row
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 20,
                        color: Color(0xFF1E293B),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Experience: ',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        staff.experience,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Qualification Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.school,
                        size: 20,
                        color: Color(0xFF1E293B),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Qualification: ',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          staff.qualification,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Dashed Line Divider
                  _buildDashedLine(),

                  const SizedBox(height: 14),

                  // Subjects Teaching Header
                  const Text(
                    'Subjects Teaching',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Bullet Points
                  ...staff.subjects.map(
                    (subj) => Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Text(
                        '• $subj',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF1E293B),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),

                  // Action Buttons (Deactivate / Verify / Remove)
                  // Only visible when in editing mode (!staff.isCurrentUser && !_isSubmitted)
                  if (!staff.isCurrentUser && !_isSubmitted) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Left Button: Deactivate or Verify
                        Expanded(
                          child: isVerified
                              ? OutlinedButton.icon(
                                  onPressed: () => _toggleVerification(staff),
                                  icon: const Icon(
                                    Icons.cancel_outlined,
                                    size: 18,
                                    color: Color(0xFFB84554),
                                  ),
                                  label: const Text(
                                    'Deactivate',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFB84554),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xFFB84554),
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                  ),
                                )
                              : OutlinedButton.icon(
                                  onPressed: () => _toggleVerification(staff),
                                  icon: const Icon(
                                    Icons.arrow_outward,
                                    size: 18,
                                    color: Color(0xFF2F405A),
                                  ),
                                  label: const Text(
                                    'Verify',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2F405A),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xFF2F405A),
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        // Right Button: Remove
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _removeStaff(staff),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Color(0xFFB84554),
                            ),
                            label: const Text(
                              'Remove',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFB84554),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFB84554),
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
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
                decoration: BoxDecoration(color: Color(0xFFE5E7EB)),
              ),
            );
          }),
        );
      },
    );
  }
}
