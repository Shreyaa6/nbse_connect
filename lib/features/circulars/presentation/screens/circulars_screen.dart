import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/dashed_container.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../auth/data/models/user_model.dart';

/// Data model representing an official NBSE Circular.
class CircularItem {
  final String id;
  final String title;
  final String date;
  final String link;
  final String district;
  final String schoolId;
  final List<String> targetRoles;

  const CircularItem({
    required this.id,
    required this.title,
    required this.date,
    required this.link,
    this.district = 'All',
    this.schoolId = 'All',
    this.targetRoles = const ['All'],
  });
}

/// Screen displaying Circulars matching user uploaded media_1795814304953_1b1927e4.jpg.
class CircularsScreen extends StatefulWidget {
  final bool isVerified;

  const CircularsScreen({
    super.key,
    this.isVerified = true,
  });

  @override
  State<CircularsScreen> createState() => _CircularsScreenState();
}

class _CircularsScreenState extends State<CircularsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<CircularItem>? _liveCirculars;

  @override
  void initState() {
    super.initState();
    _loadFirebaseCirculars();
  }

  Future<void> _loadFirebaseCirculars() async {
    if (!FirebaseService.isAvailable) return;
    try {
      final docs = await FirebaseService.fetchCirculars();
      if (!mounted || docs.isEmpty) return;
      final mapped = docs.map((d) {
        return CircularItem(
          id: d['id'] as String? ?? '',
          title: d['title'] as String? ?? '',
          date: d['date_created'] as String? ?? '',
          link: d['file'] as String? ?? '',
          district: d['district'] as String? ?? 'All',
          schoolId: d['schoolID']?.toString() ?? 'All',
        );
      }).toList();
      setState(() {
        _liveCirculars = mapped;
      });
    } catch (_) {}
  }

  static const List<CircularItem> _officialCirculars = [
    CircularItem(
      id: '1',
      title:
          '5th Edition of International Maths Olympiad - Indian Chapter - For Classes I to XII (2025)',
      date: '27th June, 2025',
      link:
          'https://firebasestorage.googleapis.com/v0/b/nbse-nagaland.firebasestorage.app/o/circulars%2F5thEditionofInternationalMathsOlympiad-IndianChapter-ForClassesItoXII(2025)_circular__6435028?alt=media&token=fed82870-b68b-4237-aaf1-e3b2cdd05f83',
      targetRoles: ['All', 'Teacher', 'Principal', 'Vice Principal / Assistant HM'],
    ),
    CircularItem(
      id: '2',
      title:
          'Career Sensitivity Program for Class XII Students and their Parents',
      date: '5th February, 2025',
      link:
          'https://firebasestorage.googleapis.com/v0/b/nbse-nagaland.firebasestorage.app/o/circulars%2FCareerSensitivityProgramforClassXIIStudentsandtheirParents_circular__6435029?alt=media&token=fed82870-b68b-4237-aaf1-e3b2cdd05f83',
      targetRoles: ['All', 'Teacher', 'Principal', 'Vice Principal / Assistant HM'],
    ),
    CircularItem(
      id: '3',
      title:
          'Submission of Form 6 (A/B/C/D) Annual Faculty and Quality Data Returns',
      date: '15th January, 2026',
      link:
          'https://firebasestorage.googleapis.com/v0/b/nbse-nagaland.firebasestorage.app/o/circulars%2F5thEditionofInternationalMathsOlympiad-IndianChapter-ForClassesItoXII(2025)_circular__6435028?alt=media&token=fed82870-b68b-4237-aaf1-e3b2cdd05f83',
      targetRoles: [
        'Principal',
        'Vice Principal / Assistant HM',
        'Super Admin',
      ],
    ),
    CircularItem(
      id: '4',
      title:
          'Center Superintendent Instructions for HSLC & HSSLC Examination Centers',
      date: '10th February, 2026',
      link:
          'https://firebasestorage.googleapis.com/v0/b/nbse-nagaland.firebasestorage.app/o/circulars%2FCareerSensitivityProgramforClassXIIStudentsandtheirParents_circular__6435029?alt=media&token=fed82870-b68b-4237-aaf1-e3b2cdd05f83',
      targetRoles: [
        'NBSE Officer',
        'Super Admin',
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CircularItem> _getFilteredCirculars(UserModel user) {
    final source = (_liveCirculars != null && _liveCirculars!.isNotEmpty)
        ? _liveCirculars!
        : _officialCirculars;
    final currentRole = user.role;
    final isBoardOrAdmin = currentRole == 'Super Admin' ||
        currentRole == 'NBSE Officer' ||
        currentRole == 'Form 6 Assistant' ||
        currentRole == 'Subject Coordinator';
    final roleRelevant = source.where((item) {
      if (!isBoardOrAdmin && FirebaseService.isAvailable) {
        final distMatch = item.district.toLowerCase() == 'all' ||
            item.district.toLowerCase() == user.district.toLowerCase();
        final schoolMatch = item.schoolId.toLowerCase() == 'all' ||
            item.schoolId == user.schoolCode;
        if (!distMatch || !schoolMatch) return false;
      }
      if (item.targetRoles.contains('All')) return true;
      if (item.targetRoles.contains(currentRole)) return true;
      if (isBoardOrAdmin) return true;
      return false;
    }).toList();

    if (_searchQuery.isEmpty) return roleRelevant;
    final query = _searchQuery.toLowerCase();
    return roleRelevant.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.date.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openCircularLink(CircularItem circular) async {
    final uri = Uri.parse(circular.link);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Opening link: ${circular.link}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF2F405A),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.link, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Opening link: ${circular.link}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF2F405A),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void _shareCircular(CircularItem circular) {
    Clipboard.setData(ClipboardData(text: circular.link)).catchError((_) {});
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Circular link copied to clipboard!\n${circular.link}',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF2F405A),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        final currentUser = user ?? AuthService.currentUser;
        final filtered = _getFilteredCirculars(currentUser);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: const NbseAppBar(),
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title 'Circulars'
                const Text(
                  'Circulars',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2229),
                  ),
                ),
                const SizedBox(height: 18),

                if (!currentUser.isVerified) ...[
                  DashedContainer(
                    backgroundColor: const Color(0xFFDEEBFC),
                    color: const Color(0xFF2F405A),
                    borderRadius: 10.0,
                    strokeWidth: 1.2,
                    dashLength: 5.0,
                    gapLength: 4.0,
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                    child: const Center(
                      child: Text(
                        'Your account is under verification',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2F405A),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                // Exact Search Bar matching media_1795814304953_1b1927e4.jpg
                Theme(
                  data: Theme.of(context).copyWith(
                    inputDecorationTheme: const InputDecorationTheme(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                    ),
                  ),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          color: Color(0xFF212121),
                          size: 24,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textAlignVertical: TextAlignVertical.center,
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val.trim();
                              });
                            },
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF212121),
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF424242),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              filled: false,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            behavior: HitTestBehavior.opaque,
                            child: const Padding(
                              padding: EdgeInsets.only(left: 8.0),
                              child: Icon(
                                Icons.close,
                                color: Color(0xFF212121),
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Circulars List or Empty State matching media_1795814304953_1b1927e4.jpg
                if (filtered.isNotEmpty) ...[
                  for (final circular in filtered) _buildCircularCard(circular),
                ] else ...[
                  const SizedBox(height: 40),
                  Center(
                    child: Image.asset(
                      'assets/images/assets_empty.gif',
                      height: 340,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
                ],

                const SizedBox(height: 180),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCircularCard(CircularItem circular) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFDFECFD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2F405A),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.8),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Content (Title & Date) - Tap to open link
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openCircularLink(circular),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            circular.title,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E2229),
                              height: 1.28,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            circular.date,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Vertical Dashed Divider matching media_1795814304953_1b1927e4.jpg
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: CustomPaint(
                  size: const Size(1, double.infinity),
                  painter: const _DashedVerticalLinePainter(
                    color: Color(0xFF2F405A),
                  ),
                ),
              ),

              // Share Button (Navy circle with filled white share icon)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _shareCircular(circular),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        height: 42,
                        width: 42,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF2F405A),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.share,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for the vertical dashed separator line inside each circular card.
class _DashedVerticalLinePainter extends CustomPainter {
  final Color color;

  const _DashedVerticalLinePainter({
    required this.color,
  });

  static const double dashHeight = 3.5;
  static const double dashGap = 3.0;
  static const double strokeWidth = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    double startY = 0;
    while (startY < size.height) {
      final endY = (startY + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(
        Offset(0, startY),
        Offset(0, endY),
        paint,
      );
      startY += dashHeight + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedVerticalLinePainter oldDelegate) =>
      color != oldDelegate.color;
}
