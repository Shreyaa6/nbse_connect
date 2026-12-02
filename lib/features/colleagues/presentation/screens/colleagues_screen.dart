import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Colleague data representation matching NBSE Connect staff records.
class ColleagueData {
  final String id;
  final String name;
  final String role;
  final String experience;
  final String qualification;
  final List<String> subjects;
  final String imagePath;
  final bool isCurrentUser;
  bool isVerified;

  ColleagueData({
    required this.id,
    required this.name,
    required this.role,
    required this.experience,
    required this.qualification,
    required this.subjects,
    required this.imagePath,
    this.isCurrentUser = false,
    this.isVerified = true,
  });
}

/// View Staffs / Colleagues screen exactly matching user screenshots.
class ColleaguesScreen extends StatefulWidget {
  const ColleaguesScreen({super.key});

  @override
  State<ColleaguesScreen> createState() => _ColleaguesScreenState();
}

class _ColleaguesScreenState extends State<ColleaguesScreen> {
  // Set of currently expanded staff IDs
  final Set<String> _expandedIds = {};

  late List<ColleagueData> _staffList;
  Timer? _snackBarTimer;

  @override
  void dispose() {
    _snackBarTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initializeStaffList();
    _loadFirebaseColleagues();
  }

  Future<void> _loadFirebaseColleagues() async {
    if (!FirebaseService.isAvailable) return;
    final currentUser = AuthService.currentUser;
    if (currentUser.schoolCode.isEmpty) return;
    try {
      final docs = await FirebaseService.fetchColleagues(currentUser.schoolCode);
      if (!mounted || docs.isEmpty) return;
      final loaded = docs.map((d) {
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
        addClassSubjects('class8Subject', 'Class 8');
        addClassSubjects('class9Subject', 'Class 9');
        addClassSubjects('class10Subject', 'Class 10');
        addClassSubjects('class11Subject', 'Class 11');
        addClassSubjects('class12Subject', 'Class 12');

        final uid = d['userID'] as String? ?? d['id'] as String? ?? '';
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
      }).toList();
      setState(() {
        _staffList = loaded;
      });
    } catch (_) {}
  }

  void _initializeStaffList() {
    final currentEmail = AuthService.currentUser.email;
    if (currentEmail.toLowerCase() == 'headmaster.demo@example.com') {
      _staffList = [
        ColleagueData(
          id: 'h1',
          name: 'Christy Tsopoe',
          role: 'Teacher',
          experience: '7 Years',
          qualification: '',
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
        ColleagueData(id: 'h9', name: 'Y,Nyamo Jamio', role: 'Teacher', experience: '11 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 10 (Mathematics)'], imagePath: 'assets/images/staff_vichozho.png', isVerified: true),
        ColleagueData(id: 'h10', name: 'Nzanthung Patton', role: 'Teacher', experience: '8 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 10 (Science)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(id: 'h11', name: 'Mhonremo N Kikon', role: 'Teacher', experience: '6 Years', qualification: 'B.A, B.Ed', subjects: ['Class 9 (Lotha)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'h12', name: 'Kavitoli', role: 'Teacher', experience: '5 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (English)'], imagePath: 'assets/images/staff_menusenu.png', isVerified: true),
        ColleagueData(id: 'h13', name: 'K . Thunglano Lotha', role: 'Teacher', experience: '9 Years', qualification: 'M.A, B.Ed', subjects: ['Class 9 (English)'], imagePath: 'assets/images/staff_tosovinu.png', isVerified: true),
        ColleagueData(id: 'h14', name: 'Wochumo Jami', role: 'Teacher', experience: '7 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (Social Sciences)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'h15', name: 'Mhasisietuo', role: 'Teacher', experience: '5 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 8 (Science)'], imagePath: 'assets/images/staff_vichozho.png', isVerified: true),
      ];
      return;
    }

    if (currentEmail.toLowerCase() == 'cs.demo@example.com') {
      _staffList = [
        ColleagueData(
          id: 'b1',
          name: 'L TIAMEREN LONGKUMER',
          role: 'Center Superintendent',
          experience: '20 Years',
          qualification: '',
          subjects: ['Class 8 (Mathematics)', 'Class 9 (Science)'],
          imagePath: 'assets/images/ghss_bhandari_avatar.png',
          isCurrentUser: true,
          isVerified: true,
        ),
        ColleagueData(id: 'b2', name: 'Thunglamo Lotha', role: 'Teacher', experience: '12 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (Social Sciences)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'b3', name: 'Lichambemo N. Odyuo', role: 'Teacher', experience: '10 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 9 (Mathematics)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(id: 'b4', name: 'A. Nrithung Patton', role: 'Teacher', experience: '8 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 8 (Science)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'b5', name: 'M Mhabemo Humtsoe', role: 'Teacher', experience: '7 Years', qualification: 'B.A, B.Ed', subjects: ['Class 9 (English)'], imagePath: 'assets/images/staff_vichozho.png', isVerified: true),
        ColleagueData(id: 'b6', name: 'N ESTHER ODYUO', role: 'Teacher', experience: '9 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (English)'], imagePath: 'assets/images/staff_vitonu.png', isVerified: true),
        ColleagueData(id: 'b7', name: 'Tsenthungo Yanthan', role: 'Teacher', experience: '6 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (Social Sciences)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'b8', name: 'T Marina Kikon', role: 'Teacher', experience: '5 Years', qualification: 'B.Sc, B.Ed', subjects: ['Pre-Primary to Class 7'], imagePath: 'assets/images/staff_peteneino.png', isVerified: true),
        ColleagueData(id: 'b9', name: 'Binod Pariyar', role: 'Teacher', experience: '11 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 11 (Mathematics)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(id: 'b10', name: 'TRACY HUMTSOE', role: 'Teacher', experience: '6 Years', qualification: 'B.A, B.Ed', subjects: ['Class 9 (English)'], imagePath: 'assets/images/staff_lolenu.png', isVerified: true),
        ColleagueData(id: 'b11', name: 'N Abeni Ovung', role: 'Teacher', experience: '8 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (Lotha)'], imagePath: 'assets/images/staff_kelesenu.png', isVerified: true),
        ColleagueData(id: 'b12', name: 'Thungchiyamo Lotha', role: 'Teacher', experience: '14 Years', qualification: 'M.A, B.Ed', subjects: ['Class 12 (History)'], imagePath: 'assets/images/staff_menusenu.png', isVerified: true),
        ColleagueData(id: 'b13', name: 'T. MHATHUNG EZUNG', role: 'Vice Principal / Assistant HM', experience: '15 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 12 (Physics)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'b14', name: 'Temjenjungla', role: 'Teacher', experience: '7 Years', qualification: 'M.A, B.Ed', subjects: ['Class 11 (English)'], imagePath: 'assets/images/staff_tosovinu.png', isVerified: true),
        ColleagueData(id: 'b15', name: 'B.Libeni Yanthan', role: 'Teacher', experience: '6 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (English)'], imagePath: 'assets/images/staff_semhanu.png', isVerified: true),
        ColleagueData(id: 'b16', name: 'R DAVID TSOPOE', role: 'Teacher', experience: '9 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 11 (Chemistry)'], imagePath: 'assets/images/staff_vichozho.png', isVerified: true),
        ColleagueData(id: 'b17', name: 'Lichanbeni', role: 'Teacher', experience: '5 Years', qualification: 'B.A, B.Ed', subjects: ['Pre-Primary to Class 7'], imagePath: 'assets/images/staff_kikrosanu.png', isVerified: true),
        ColleagueData(id: 'b18', name: 'A Mhabeni Mozhui', role: 'Teacher', experience: '8 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (Social Sciences)'], imagePath: 'assets/images/staff_novinu.png', isVerified: true),
        ColleagueData(id: 'b19', name: 'Chenithung Lotha', role: 'Teacher', experience: '10 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 9 (Science)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(id: 'b20', name: 'B. Lopilo Shitiri', role: 'Teacher', experience: '7 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (Social Sciences)'], imagePath: 'assets/images/staff_keneidenu.png', isVerified: true),
        ColleagueData(id: 'b21', name: 'Nyanthung N Rangthang', role: 'Teacher', experience: '9 Years', qualification: 'M.A, B.Ed', subjects: ['Class 11 (Political Science)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'b22', name: 'Chumben Ovung', role: 'Teacher', experience: '6 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 8 (Mathematics)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'b23', name: 'S Emilo Ngullie', role: 'Teacher', experience: '5 Years', qualification: 'B.A, B.Ed', subjects: ['Class 9 (English)'], imagePath: 'assets/images/staff_seketonu.png', isVerified: true),
        ColleagueData(id: 'b24', name: 'Shahlen Nyiam', role: 'Teacher', experience: '4 Years', qualification: 'B.A, B.Ed', subjects: ['Pre-Primary to Class 7'], imagePath: 'assets/images/staff_rokolhusieno.png', isVerified: true),
        ColleagueData(id: 'b25', name: 'R,Daniel Lotha', role: 'Teacher', experience: '8 Years', qualification: 'B.A, B.Ed', subjects: ['Class 10 (English)'], imagePath: '', isVerified: true),
        ColleagueData(id: 'b26', name: 'Merent.molier@Gmail.com', role: 'Principal / HM', experience: '18 Years', qualification: 'M.A, M.Ed', subjects: ['Class 12 (Education)'], imagePath: 'assets/images/ghss_bhandari_avatar.png', isVerified: true),
        ColleagueData(id: 'b27', name: 'Ishmail Odyuo', role: 'Teacher', experience: '6 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 9 (Science)'], imagePath: '', isVerified: true),
      ];
      return;
    }

    if (currentEmail.toLowerCase() == 'cs.special.demo@example.com') {
      _staffList = [
        ColleagueData(id: 'n1', name: 'Thongo Nyakba K Konyak', role: 'Teacher', experience: '8 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (Social Sciences)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'n2', name: 'Yevika Joshua', role: 'Teacher', experience: '6 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 9 (Science)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(id: 'n3', name: 'NYAMSHAN Konyak', role: 'Teacher', experience: '5 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (English)'], imagePath: 'assets/images/staff_kikrosanu.png', isVerified: true),
        ColleagueData(id: 'n4', name: 'Pushpanjali Tirkey', role: 'Teacher', experience: '7 Years', qualification: 'M.A, B.Ed', subjects: ['Class 9 (Hindi)'], imagePath: 'assets/images/staff_semhanu.png', isVerified: true),
        ColleagueData(id: 'n5', name: 'Raneta Mola K', role: 'Teacher', experience: '4 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 8 (Mathematics)'], imagePath: 'assets/images/staff_tosovinu.png', isVerified: true),
        ColleagueData(id: 'n6', name: 'Celestin Dung Dung', role: 'Teacher', experience: '10 Years', qualification: 'M.A, B.Ed', subjects: ['Class 11 (English)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'n7', name: 'Peter Mobo', role: 'Teacher', experience: '6 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 9 (Mathematics)'], imagePath: 'assets/images/staff_vichozho.png', isVerified: true),
        ColleagueData(id: 'n8', name: 'Neshe Maohnyu K', role: 'Teacher', experience: '5 Years', qualification: 'B.A, B.Ed', subjects: ['Pre-Primary to Class 7'], imagePath: 'assets/images/staff_vitonu.png', isVerified: true),
        ColleagueData(id: 'n9', name: 'Elika', role: 'Teacher', experience: '4 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (English)'], imagePath: 'assets/images/staff_peteneino.png', isVerified: true),
        ColleagueData(id: 'n10', name: 'Lucy Konyak H', role: 'Teacher', experience: '7 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (Social Sciences)'], imagePath: 'assets/images/staff_lolenu.png', isVerified: true),
        ColleagueData(id: 'n11', name: 'ALKA SARITA KIRO', role: 'Teacher', experience: '9 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 12 (Biology)'], imagePath: 'assets/images/staff_kelesenu.png', isVerified: true),
        ColleagueData(id: 'n12', name: 'Rina Longa', role: 'Teacher', experience: '6 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 9 (Science)'], imagePath: 'assets/images/staff_menusenu.png', isVerified: true),
        ColleagueData(id: 'n13', name: 'L. Ngushu Davidson Konyak', role: 'Teacher', experience: '5 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (English)'], imagePath: 'assets/images/staff_hoketo.png', isVerified: true),
        ColleagueData(id: 'n14', name: 'L Neangmei Konyak', role: 'Teacher', experience: '4 Years', qualification: 'B.A, B.Ed', subjects: ['Pre-Primary to Class 7'], imagePath: 'assets/images/staff_novinu.png', isVerified: true),
        ColleagueData(id: 'n15', name: 'T Nemang Angel', role: 'Teacher', experience: '5 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (Social Sciences)'], imagePath: 'assets/images/staff_keneidenu.png', isVerified: true),
        ColleagueData(id: 'n16', name: 'Boniface Meye Metpong L', role: 'Teacher', experience: '8 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 11 (Mathematics)'], imagePath: 'assets/images/staff_vingore.png', isVerified: true),
        ColleagueData(id: 'n17', name: 'TOJUS THOMAS', role: 'Teacher', experience: '11 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 12 (Physics)'], imagePath: 'assets/images/staff_tepusuto.png', isVerified: true),
        ColleagueData(id: 'n18', name: 'Sr. Jyothis', role: 'Teacher', experience: '9 Years', qualification: 'M.A, B.Ed', subjects: ['Class 11 (Political Science)'], imagePath: 'assets/images/staff_seketonu.png', isVerified: true),
        ColleagueData(id: 'n19', name: 'Nyimang Mansa', role: 'Teacher', experience: '6 Years', qualification: 'B.A, B.Ed', subjects: ['Class 8 (Social Sciences)'], imagePath: 'assets/images/staff_rokolhusieno.png', isVerified: true),
        ColleagueData(id: 'n20', name: 'Bridget', role: 'Teacher', experience: '7 Years', qualification: 'M.A, B.Ed', subjects: ['Class 9 (English)'], imagePath: '', isVerified: true),
        ColleagueData(id: 'n21', name: 'C. Jacinta Lelang Monyu', role: 'Teacher', experience: '5 Years', qualification: 'B.Sc, B.Ed', subjects: ['Class 8 (Science)'], imagePath: 'assets/images/staff_amhanu.png', isVerified: true),
        ColleagueData(id: 'n22', name: 'Kevishi Solomon', role: 'Principal / HM', experience: '17 Years', qualification: 'MA B. Ed.', subjects: ['Class 12 (History)'], imagePath: 'assets/images/kevishi_avatar.png', isCurrentUser: true, isVerified: true),
        ColleagueData(id: 'n23', name: 'Vingosele Vitso', role: 'Teacher', experience: '6 Years', qualification: 'M.A, B.Ed', subjects: ['Class 10 (English)'], imagePath: 'assets/images/staff_vitonu.png', isVerified: true),
        ColleagueData(id: 'n24', name: 'Samuel Chetri', role: 'Teacher', experience: '8 Years', qualification: 'M.Com, B.Ed', subjects: ['Class 11 (Commerce)'], imagePath: 'assets/images/staff_vichozho.png', isVerified: true),
        ColleagueData(id: 'n25', name: 'Rajan.A.s', role: 'Teacher', experience: '10 Years', qualification: 'M.Sc, B.Ed', subjects: ['Class 12 (Chemistry)'], imagePath: '', isVerified: true),
      ];
      return;
    }

    final isVithuto = currentEmail == 'vp.demo@example.com';

    _staffList = [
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
        experience: '7 Years',
        qualification: 'M.A (Tenyidie)',
        subjects: [
          'Class 8 (MIL / Tenyidie)',
          'Class 9 (MIL / Tenyidie)',
          'Class 10 (MIL / Tenyidie)',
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
        experience: '10 Years',
        qualification: 'M.A, B.Ed',
        subjects: [
          'Pre-Primary to Class 7',
          'Class 9 (Social Sciences)',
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
    final index = _staffList.indexOf(staff);
    setState(() {
      _staffList.removeAt(index);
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
              _staffList.insert(index, staff);
            });
          },
        ),
        duration: const Duration(milliseconds: 3200),
      ),
    );

    // Guaranteed auto-dismiss after 3.2 seconds so it never gets stuck due to mouse hover on web
    _snackBarTimer = Timer(const Duration(milliseconds: 3200), () {
      if (mounted) {
        messenger.hideCurrentSnackBar();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      extendBody: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Navy Header (Branding + Titles)
          Container(
            color: const Color(0xFF2F405A),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: topPadding > 0 ? topPadding + 10 : 36,
                    left: 20,
                    right: 20,
                    bottom: 22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Branding Bar (Logo + Seal)
                      Row(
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
                      const SizedBox(height: 24),
                      // "View Staffs" Title
                      const Text(
                        'View Staffs',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // School subtitle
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

          // Content Area (Identical background to Home screen, cards scroll behind floating bar)
          Expanded(
            child: Container(
              color: const Color(0xFFF4F5F9),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 180),
                children: [
                  const Text(
                    'Find your colleagues',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._staffList.map((staff) => _buildColleagueCard(staff)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NbseBottomNavBar(
        currentIndex: -1,
        onTap: (index) {
          MainNavigationController.switchTab(context, index);
        },
      ),
    );
  }

  Widget _buildColleagueCard(ColleagueData staff) {
    final isExpanded = _expandedIds.contains(staff.id);
    final isVerified = staff.isVerified;

    // Status badge & avatar border colors
    final badgeColor = isVerified ? const Color(0xFF10B981) : const Color(0xFFDC2626);
    final badgeIcon = isVerified ? Icons.check : Icons.close;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.0),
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
          // Header Row (Clickable)
          InkWell(
            onTap: () => _toggleExpanded(staff.id),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  // Avatar with Verified / Unverified Badge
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
                            child: Icon(
                              badgeIcon,
                              size: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  // Staff Name & Role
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

                  // Action Buttons (Deactivate / Verify / Remove) - hidden for Teachers and Center Superintendents
                  if (AuthService.currentUser.role != 'Teacher' &&
                      !AuthService.currentUser.role.contains('Center Superintendent') &&
                      !staff.isCurrentUser) ...[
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
                                    color: Color(0xFFB9A34E),
                                  ),
                                  label: const Text(
                                    'Deactivate',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFB9A34E),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xFFB9A34E),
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
