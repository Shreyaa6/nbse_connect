import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../auth/data/models/user_model.dart';

/// Screen allowing teachers and Vice Principals to update employment and experience details.
/// Matches media_1795644578126_cf50c7e9.png, cc5ff4c9.png, 80ac8d5e.png, and dropdowns.
class AddExperienceScreen extends StatefulWidget {
  const AddExperienceScreen({super.key});

  @override
  State<AddExperienceScreen> createState() => _AddExperienceScreenState();
}

class _AddExperienceScreenState extends State<AddExperienceScreen> {
  String _selectedDistrict = 'Kohima';
  String _selectedSchool = 'Select School in Kohima';
  final _experienceController = TextEditingController();
  final _qualificationController = TextEditingController();
  Map<String, List<String>> _schoolsByDistrict = {};

  bool _isTeachingPrePrimary = false;
  bool _isTeachingClass8 = false;
  bool _isTeachingClass9 = false;
  bool _isTeachingClass10 = false;
  bool _isTeachingClass11 = false;
  bool _isTeachingClass12 = false;

  final List<String> _class8Subjects = [];
  final List<String> _class9Subjects = [];
  final List<String> _class10Subjects = [];
  final List<String> _class11Subjects = [];
  final List<String> _class12Subjects = [];

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    final lowerEmail = user.email.toLowerCase();
    if (lowerEmail == 'vp.demo@example.com') {
      _selectedDistrict = 'Kohima';
      _selectedSchool = '2604 - Viswema Baptist School, Viswema';
      _experienceController.text = '9';
      _qualificationController.text = 'MBA';
      _isTeachingPrePrimary = true;
      _isTeachingClass8 = false;
      _isTeachingClass9 = true;
      _isTeachingClass10 = true;
      _isTeachingClass11 = false;
      _isTeachingClass12 = false;
      _class9Subjects.add('Book Keeping and Accountancy');
    } else if (lowerEmail == 'cs.special.demo@example.com') {
      _selectedDistrict = 'Mon';
      _selectedSchool = '5303 - Newman Hr. Sec. School, Tobu';
      _experienceController.text = '17';
      _qualificationController.text = 'MA B. Ed.';
      _isTeachingPrePrimary = false;
      _isTeachingClass8 = false;
      _isTeachingClass9 = false;
      _isTeachingClass10 = false;
      _isTeachingClass11 = false;
      _isTeachingClass12 = true;
      _class9Subjects.clear();
      _class12Subjects.add('History');
    } else if (lowerEmail == 'cs.demo@example.com') {
      _selectedDistrict = 'Wokha';
      _selectedSchool = '8102 - Govt. Hr. Sec. School, Bhandari';
      _experienceController.text = '20';
      _qualificationController.text = '';
      _isTeachingPrePrimary = false;
      _isTeachingClass8 = true;
      _isTeachingClass9 = true;
      _isTeachingClass10 = false;
      _isTeachingClass11 = false;
      _isTeachingClass12 = false;
      _class8Subjects.add('Mathematics');
      _class9Subjects
        ..clear()
        ..add('Science');
    } else if (lowerEmail == 'headmaster.demo@example.com') {
      _selectedDistrict = 'Wokha';
      _selectedSchool = '8221 - Govt. High School, L.Longidang';
      _experienceController.text = '28';
      _qualificationController.text = 'B.A., B.Ed.';
      _isTeachingPrePrimary = false;
      _isTeachingClass8 = false;
      _isTeachingClass9 = false;
      _isTeachingClass10 = false;
      _isTeachingClass11 = false;
      _isTeachingClass12 = false;
      _class9Subjects.clear();
    } else {
      if (_districts.contains(user.district)) {
        _selectedDistrict = user.district;
      }
      if (user.schoolCode.isNotEmpty) {
        _selectedSchool = user.schoolWithCode;
      } else {
        _selectedSchool = 'Select School in $_selectedDistrict';
      }
      _experienceController.text = user.experience;
      _qualificationController.text = user.qualification;
      _isTeachingPrePrimary =
          user.subjectsTeaching.any((s) => s.startsWith('Pre-Primary'));
      void hydrateClass(
          String prefix, List<String> target, void Function(bool) setFlag) {
        final match = user.subjectsTeaching
            .cast<String?>()
            .firstWhere((s) => s!.startsWith('$prefix '), orElse: () => null);
        if (match != null) {
          setFlag(true);
          final start = match.indexOf('(');
          final end = match.lastIndexOf(')');
          if (start != -1 && end > start) {
            final inner = match.substring(start + 1, end);
            if (inner != 'Subject not specified') {
              target.addAll(
                inner.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty),
              );
            }
          }
        }
      }

      hydrateClass('Class 8', _class8Subjects, (v) => _isTeachingClass8 = v);
      hydrateClass('Class 9', _class9Subjects, (v) => _isTeachingClass9 = v);
      hydrateClass('Class 10', _class10Subjects, (v) => _isTeachingClass10 = v);
      hydrateClass('Class 11', _class11Subjects, (v) => _isTeachingClass11 = v);
      hydrateClass('Class 12', _class12Subjects, (v) => _isTeachingClass12 = v);
    }
    _loadFirebaseSchools();
  }

  Future<void> _loadFirebaseSchools() async {
    if (!FirebaseService.isAvailable) return;
    try {
      final map = await FirebaseService.fetchAllSchoolsByDistrict();
      if (!mounted || map.isEmpty) return;
      setState(() {
        _schoolsByDistrict = map;
      });
    } catch (_) {}
  }

  List<String> get _availableSchoolsForDistrict {
    final distKey = _selectedDistrict.trim().toLowerCase();
    final distSchools = _schoolsByDistrict[distKey];
    if (distSchools != null && distSchools.isNotEmpty) {
      return distSchools;
    }
    final allLoaded = _schoolsByDistrict['_all'];
    if (allLoaded != null && allLoaded.isNotEmpty) {
      return allLoaded;
    }
    return _schools;
  }

  static const List<String> _districts = [
    'Kohima',
    'Dimapur',
    'Chümoukedima',
    'Shamator',
    'Mokokchung',
    'Wokha',
    'Zunheboto',
    'Mon',
    'Phek',
    'Tuensang',
    'Peren',
    'Kiphire',
    'Longleng',
    'Noklak',
    'Niuland',
    'Tseminyu',
  ];

  static const List<String> _schools = [
    '2101 - Rüzhükhrie Govt. Hr. Sec. School, Kohima',
    '2103 - Dr. Neilhouzhü Kire Govt. Hr. Sec. School, Seikhazou',
    '2604 - Viswema Baptist School, Viswema',
    '5303 - Newman Hr. Sec. School, Tobu',
    '8102 - Govt. Hr. Sec. School, Bhandari',
    '8221 - Govt. High School, L.Longidang',
    '30042 - Temjen Memorial School, Kuthur',
    '2207 - Govt. High School, Sendenyu',
    '2213 - Govt. High School, Kasha',
    '2214 - Govt. High School, Phenshunyu',
    '2227 - PM SHRI Govt. High School Naharbari, Dimapur',
    '4502 - Green River Valley High School, Changtongya',
  ];

  static const List<String> _allSubjects = [
    'Agriculture',
    'Alternative English',
    'Ao',
    'Artificial Intelligence',
    'Automotive',
    'Bengali',
    'Beauty and Wellness',
    'Book Keeping and Accountancy',
    'Electronics & Hardware',
    'Environmental Education',
    'English',
    'Foundation of Information Technology',
    'Hindi',
    'History',
    'Home Science',
    'Information Technology Enabled Services',
    'Lotha',
    'Mathematics A',
    'Mathematics B',
    'Multi-Skill Foundation Course',
    'Retail',
    'Science',
    'Social Sciences',
    'Sumi',
    'Tenyidie',
    'Tourism & Hospitality',
  ];

  @override
  void dispose() {
    _experienceController.dispose();
    _qualificationController.dispose();
    super.dispose();
  }

  void _showSingleSelectDropdown({
    required String title,
    required String currentValue,
    required List<String> items,
    required ValueChanged<String> onSelected,
    bool showSearch = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = query.isEmpty
                ? items
                : items.where((i) => i.toLowerCase().contains(query.toLowerCase())).toList();

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Center drag indicator
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (showSearch) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, size: 20, color: Color(0xFF6B7280)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                onChanged: (val) => setModalState(() => query = val.trim()),
                                textAlignVertical: TextAlignVertical.center,
                                decoration: const InputDecoration(
                                  hintText: 'Search',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 14.5,
                                    color: Color(0xFF6B7280),
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            if (query.isNotEmpty)
                              GestureDetector(
                                onTap: () => setModalState(() => query = ''),
                                child: const Icon(Icons.close, size: 18, color: Color(0xFF6B7280)),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  // Scrollable list showing 3-4 items visible
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 215),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (context, idx) {
                        final item = filtered[idx];
                        final isSelected = item == currentValue;
                        return InkWell(
                          onTap: () {
                            onSelected(item);
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            color: isSelected ? const Color(0xFFF3F4F6) : Colors.white,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14.5,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      color: const Color(0xFF1E2229),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check, color: Color(0xFF2CB67D), size: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSubjectMultiSelectDropdown({
    required List<String> currentSelected,
    required ValueChanged<String> onAddSubject,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = query.isEmpty
                ? _allSubjects
                : _allSubjects.where((i) => i.toLowerCase().contains(query.toLowerCase())).toList();

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      'Select Subject(s)',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Search box matching screenshots
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, size: 20, color: Color(0xFF6B7280)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              onChanged: (val) => setModalState(() => query = val.trim()),
                              textAlignVertical: TextAlignVertical.center,
                              decoration: const InputDecoration(
                                hintText: 'Search Subject',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14.5,
                                  color: Color(0xFF6B7280),
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (query.isNotEmpty)
                            GestureDetector(
                              onTap: () => setModalState(() => query = ''),
                              child: const Icon(Icons.close, size: 18, color: Color(0xFF6B7280)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Scrollable list showing 3-4 items visible
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 215),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (context, idx) {
                        final item = filtered[idx];
                        final isAlreadyAdded = currentSelected.contains(item);
                        return InkWell(
                          onTap: () {
                            if (!isAlreadyAdded) {
                              onAddSubject(item);
                            }
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            color: isAlreadyAdded ? const Color(0xFFF3F4F6) : Colors.white,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14.5,
                                      fontWeight: isAlreadyAdded ? FontWeight.w600 : FontWeight.w400,
                                      color: const Color(0xFF1E2229),
                                    ),
                                  ),
                                ),
                                if (isAlreadyAdded)
                                  const Icon(Icons.check, color: Color(0xFF2CB67D), size: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        final activeUser = user ?? AuthService.currentUser;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: const NbseAppBar(showBackButton: true),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Heading matching media_1795644578126_cf50c7e9.png
                  const Text(
                    'Add Experience',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E2229),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Please make sure all the required fields are properly filled.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: Color(0xFF4A5568),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Field 1: District *
                  _buildFieldLabel('District *'),
                  const SizedBox(height: 8),
                  _buildDropdownTrigger(
                    value: _selectedDistrict,
                    onTap: () {
                      _showSingleSelectDropdown(
                        title: 'Select District',
                        currentValue: _selectedDistrict,
                        items: _districts,
                        showSearch: false,
                        onSelected: (val) => setState(() {
                          _selectedDistrict = val;
                          _selectedSchool = 'Select School in $val';
                        }),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Field 2: School (Currently Employed In) *
                  _buildFieldLabel('School (Currently Employed In) *'),
                  const SizedBox(height: 8),
                  _buildDropdownTrigger(
                    value: _selectedSchool,
                    onTap: () {
                      _showSingleSelectDropdown(
                        title: 'Select School in $_selectedDistrict',
                        currentValue: _selectedSchool,
                        items: _availableSchoolsForDistrict,
                        showSearch: true,
                        onSelected: (val) => setState(() => _selectedSchool = val),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Field 3: Total Years of Experience *
                  _buildFieldLabel('Total Years of Experience *'),
                  const SizedBox(height: 8),
                  _buildTextInputBox(
                    controller: _experienceController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 28),

                  // Question 1: Pre-Primary to Class 7?
                  _buildYesNoQuestion(
                    'Are you teaching any subject from Pre-Primary to Class 7?',
                    _isTeachingPrePrimary,
                    (val) => setState(() => _isTeachingPrePrimary = val),
                  ),
                  const SizedBox(height: 24),

                  // Question 2: Class 8?
                  _buildYesNoQuestion(
                    'Are you teaching any subject for Class 8?',
                    _isTeachingClass8,
                    (val) => setState(() => _isTeachingClass8 = val),
                  ),
                  if (_isTeachingClass8) ...[
                    const SizedBox(height: 12),
                    _buildSubjectsContainer(
                      selectedSubjects: _class8Subjects,
                      onOpenSelector: () {
                        _showSubjectMultiSelectDropdown(
                          currentSelected: _class8Subjects,
                          onAddSubject: (subj) => setState(() => _class8Subjects.add(subj)),
                        );
                      },
                      onRemoveSubject: (subj) => setState(() => _class8Subjects.remove(subj)),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Question 3: Class 9?
                  _buildYesNoQuestion(
                    'Are you teaching any subject for Class 9?',
                    _isTeachingClass9,
                    (val) => setState(() => _isTeachingClass9 = val),
                  ),
                  if (_isTeachingClass9) ...[
                    const SizedBox(height: 12),
                    _buildSubjectsContainer(
                      selectedSubjects: _class9Subjects,
                      onOpenSelector: () {
                        _showSubjectMultiSelectDropdown(
                          currentSelected: _class9Subjects,
                          onAddSubject: (subj) => setState(() => _class9Subjects.add(subj)),
                        );
                      },
                      onRemoveSubject: (subj) => setState(() => _class9Subjects.remove(subj)),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Question 4: Class 10?
                  _buildYesNoQuestion(
                    'Are you teaching any subject for Class 10?',
                    _isTeachingClass10,
                    (val) => setState(() => _isTeachingClass10 = val),
                  ),
                  if (_isTeachingClass10) ...[
                    const SizedBox(height: 12),
                    _buildSubjectsContainer(
                      selectedSubjects: _class10Subjects,
                      onOpenSelector: () {
                        _showSubjectMultiSelectDropdown(
                          currentSelected: _class10Subjects,
                          onAddSubject: (subj) => setState(() => _class10Subjects.add(subj)),
                        );
                      },
                      onRemoveSubject: (subj) => setState(() => _class10Subjects.remove(subj)),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Question 5: Class 11?
                  _buildYesNoQuestion(
                    'Are you teaching any subject for Class 11?',
                    _isTeachingClass11,
                    (val) => setState(() => _isTeachingClass11 = val),
                  ),
                  if (_isTeachingClass11) ...[
                    const SizedBox(height: 12),
                    _buildSubjectsContainer(
                      selectedSubjects: _class11Subjects,
                      onOpenSelector: () {
                        _showSubjectMultiSelectDropdown(
                          currentSelected: _class11Subjects,
                          onAddSubject: (subj) => setState(() => _class11Subjects.add(subj)),
                        );
                      },
                      onRemoveSubject: (subj) => setState(() => _class11Subjects.remove(subj)),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Question 6: Class 12?
                  _buildYesNoQuestion(
                    'Are you teaching any subject for Class 12?',
                    _isTeachingClass12,
                    (val) => setState(() => _isTeachingClass12 = val),
                  ),
                  if (_isTeachingClass12) ...[
                    const SizedBox(height: 12),
                    _buildSubjectsContainer(
                      selectedSubjects: _class12Subjects,
                      onOpenSelector: () {
                        _showSubjectMultiSelectDropdown(
                          currentSelected: _class12Subjects,
                          onAddSubject: (subj) => setState(() => _class12Subjects.add(subj)),
                        );
                      },
                      onRemoveSubject: (subj) => setState(() => _class12Subjects.remove(subj)),
                    ),
                  ],
                  const SizedBox(height: 28),

                  // Dashed Horizontal Line matching media_1795644578130_80ac8d5e.png
                  CustomPaint(
                    size: const Size(double.infinity, 1),
                    painter: _DashedLinePainter(color: const Color(0xFFD6DCE5)),
                  ),
                  const SizedBox(height: 24),

                  // Section: Personal Details
                  const Text(
                    'Personal Details',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E2229),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'To update Personal Details, go to Settings > Edit Profile',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      color: Color(0xFF4A5568),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Full Name (disabled grey input box)
                  _buildFieldLabel('Full Name'),
                  const SizedBox(height: 8),
                  _buildDisabledBox(
                    (activeUser.role.contains('Center Superintendent') ||
                            activeUser.role == 'Headmaster')
                        ? activeUser.name
                        : activeUser.name.toLowerCase(),
                  ),
                  const SizedBox(height: 18),

                  // Row: Gender & Phone Number
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Gender'),
                            const SizedBox(height: 8),
                            _buildDisabledBox(activeUser.gender),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Phone Number'),
                            const SizedBox(height: 8),
                            _buildDisabledBox(activeUser.phone),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Submit Button (Solid Navy)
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
                      onPressed: () async {
                        final user = AuthService.currentUser;
                        final parts = _selectedSchool.split(' - ');
                        final schoolCode = parts.isNotEmpty ? parts.first.trim() : user.schoolCode;
                        final schoolName = parts.length > 1 ? parts.sublist(1).join(' - ').trim() : _selectedSchool;

                        final subjectsSummary = <String>[];
                        if (_isTeachingPrePrimary) {
                          subjectsSummary.add('Pre-Primary to Class 7');
                        }
                        void addSummary(bool flag, List<String> list, String label) {
                          if (!flag) return;
                          if (list.isNotEmpty) {
                            subjectsSummary.add('$label (${list.join(', ')})');
                          } else {
                            subjectsSummary.add('$label (Subject not specified)');
                          }
                        }

                        addSummary(_isTeachingClass8, _class8Subjects, 'Class 8');
                        addSummary(_isTeachingClass9, _class9Subjects, 'Class 9');
                        addSummary(_isTeachingClass10, _class10Subjects, 'Class 10');
                        addSummary(_isTeachingClass11, _class11Subjects, 'Class 11');
                        addSummary(_isTeachingClass12, _class12Subjects, 'Class 12');

                        AuthService.currentUserNotifier.value = user.copyWith(
                          district: _selectedDistrict,
                          schoolCode: schoolCode,
                          school: schoolName,
                          experience: _experienceController.text.trim(),
                          qualification: _qualificationController.text.trim(),
                          subjectsTeaching: subjectsSummary,
                        );

                        if (FirebaseService.isAvailable) {
                          await FirebaseService.updateUserExperience(
                            userId: user.id,
                            email: user.email,
                            fields: {
                              'district': _selectedDistrict,
                              'schoolID': schoolCode,
                              'schoolName': schoolName,
                              'experiance': _experienceController.text.trim(),
                              'qualification': _qualificationController.text.trim(),
                              'isPrePrimary': _isTeachingPrePrimary,
                              'isClass8': _isTeachingClass8,
                              'isClass9': _isTeachingClass9,
                              'isClass10': _isTeachingClass10,
                              'isClass11': _isTeachingClass11,
                              'isClass12': _isTeachingClass12,
                              'class8Subject': List<String>.from(_class8Subjects),
                              'class9Subject': List<String>.from(_class9Subjects),
                              'class10Subject': List<String>.from(_class10Subjects),
                              'class11Subject': List<String>.from(_class11Subjects),
                              'class12Subject': List<String>.from(_class12Subjects),
                            },
                          ).catchError((_) {});
                        }

                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Experience details submitted successfully!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        Future.delayed(const Duration(milliseconds: 800), () {
                          if (!context.mounted) return;
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Navigator.of(context).pushReplacementNamed(AppRoutes.mainNav);
                          }
                        });
                      },
                      child: const Text(
                        'Submit',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 180),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const NbseBottomNavBar(
            currentIndex: 0,
          ),
        );
      },
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1E2229),
      ),
    );
  }

  Widget _buildDropdownTrigger({
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD6DCE5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF1E2229),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF6B7280),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInputBox({
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD6DCE5)),
      ),
      child: Center(
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: Color(0xFF1E2229),
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildDisabledBox(String text) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1E2229),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildYesNoQuestion(String question, bool currentVal, ValueChanged<bool> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1E2229),
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildRadioButton(
              label: 'Yes',
              isSelected: currentVal,
              onTap: () => onChanged(true),
            ),
            const SizedBox(width: 32),
            _buildRadioButton(
              label: 'No',
              isSelected: !currentVal,
              onTap: () => onChanged(false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRadioButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 22,
            width: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? const Color(0xFF2F405A) : Colors.transparent,
              border: Border.all(
                color: isSelected ? const Color(0xFF2F405A) : const Color(0xFF6B7280),
                width: 1.8,
              ),
            ),
            child: isSelected
                ? const Center(
                    child: Icon(Icons.check, size: 14, color: Colors.white),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E2229),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectsContainer({
    required List<String> selectedSubjects,
    required VoidCallback onOpenSelector,
    required ValueChanged<String> onRemoveSubject,
  }) {
    return InkWell(
      onTap: onOpenSelector,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD6DCE5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: selectedSubjects.isEmpty
                  ? const Text(
                      'Select Subject(s)',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5,
                        color: Color(0xFF9E9E9E),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: selectedSubjects.map((subj) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                subj,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13.5,
                                  color: Color(0xFF1E2229),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => onRemoveSubject(subj),
                                child: const Icon(
                                  Icons.cancel,
                                  size: 16,
                                  color: Color(0xFF4A5568),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF6B7280),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the horizontal dashed separator.
class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    double startX = 0;
    const dashWidth = 5.0;
    const dashGap = 4.0;

    while (startX < size.width) {
      final endX = (startX + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(startX, 0), Offset(endX, 0), paint);
      startX += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => color != oldDelegate.color;
}
