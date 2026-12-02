import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Data model representing an official NBSE duty / examination notice.
class NoticeItem {
  final String id;
  final String teacherName;
  final String message;
  final String date;
  final String subject;
  final String pdfUrl;
  String accountNumber;
  String ifsc;
  String accountName;
  String upi;
  bool isAccepted;

  NoticeItem({
    required this.id,
    required this.teacherName,
    required this.message,
    required this.date,
    required this.subject,
    required this.pdfUrl,
    this.accountNumber = '',
    this.ifsc = '',
    this.accountName = '',
    this.upi = '',
    this.isAccepted = true,
  });
}

/// View Notices screen matching user screenshots and PDF redirection requirement.
class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedTab = 'Self'; // 'Self' or 'Colleagues'
  String _searchQuery = '';

  static const String _defaultPdfUrl =
      'https://firebasestorage.googleapis.com/v0/b/nbse-nagaland.firebasestorage.app/o/circulars%2F5thEditionofInternationalMathsOlympiad-IndianChapter-ForClassesItoXII(2025)_circular__6435028?alt=media&token=fed82870-b68b-4237-aaf1-e3b2cdd05f83';

  late List<NoticeItem> _colleagueNotices;
  late List<NoticeItem> _selfNotices;

  @override
  void initState() {
    super.initState();
    _loadFirebaseNotices();
    final isChipeno = AuthService.currentUser.email.toLowerCase() == 'headmaster.demo@example.com';
    _colleagueNotices = isChipeno
        ? [
            NoticeItem(
              id: 'c1',
              teacherName: 'Christy Tsopoe',
              message:
                  'You have been appointed as an examiner for HSLC 2026 in English subject. Kindly report to the Board\'s office on 2nd March 2026 by 11 AM positively. Please see the notification attached.',
              date: '27th January, 2026',
              subject: 'English',
              pdfUrl: _defaultPdfUrl,
              isAccepted: false,
            ),
          ]
        : [
            NoticeItem(
              id: '1',
              teacherName: 'Vitonu Neikha',
              message:
                  'Please report for evaluation duty on 25th February 2026 (Wednesday) at 10 am, Science-in charge room no-19 Block II NBSE Office. Notification for the same is attached.',
              date: '3rd February, 2026',
              subject: 'Science',
              pdfUrl: _defaultPdfUrl,
              isAccepted: true,
            ),
            NoticeItem(
              id: '2',
              teacherName: 'Vingore Neikha',
              message:
                  'Please report for evaluation duty on 26th February 2026 (Thursday) at 10 am, Mathematics-in charge room no-14 Block I NBSE Office. Notification for the same is attached.',
              date: '3rd February, 2026',
              subject: 'Mathematics',
              pdfUrl: _defaultPdfUrl,
              isAccepted: true,
            ),
          ];
    // Under Self, user currently has no pending notices (shows empty illustration matching Screenshot)
    _selfNotices = [];
  }

  Future<void> _loadFirebaseNotices() async {
    if (!FirebaseService.isAvailable) return;
    final user = AuthService.currentUser;
    try {
      final selfDocs = await FirebaseService.fetchRequests(user.id);
      final schoolDocs = await FirebaseService.fetchRequestsBySchool(
        user.schoolCode,
        schoolName: user.school,
      );
      if (!mounted) return;
      NoticeItem mapDoc(Map<String, dynamic> d) => NoticeItem(
            id: d['id'] as String? ?? '',
            teacherName: d['fullName'] as String? ?? 'Teacher',
            message: d['message'] as String? ?? '',
            date: d['date_created'] as String? ?? '',
            subject: d['subject'] as String? ?? '',
            pdfUrl: (d['file'] as String?)?.isNotEmpty == true
                ? d['file'] as String
                : _defaultPdfUrl,
            accountNumber: d['accountNumber']?.toString() ?? '',
            ifsc: d['ifsc']?.toString() ?? '',
            accountName: d['accountName']?.toString() ?? '',
            upi: d['upi']?.toString() ?? '',
            isAccepted: (d['status'] as String? ?? '').toLowerCase() == 'accepted',
          );
      setState(() {
        _selfNotices = selfDocs.map(mapDoc).toList();
        _colleagueNotices = schoolDocs.map(mapDoc).toList();
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openPdf(String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open notice file. Please check link.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Opening notice file...'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final isSpecialCase = user.role.contains('Center Superintendent');
    final showColleaguesTab =
        user.role.contains('Principal') || user.role.contains('Headmaster');
    final isChipeno = user.email.toLowerCase() == 'headmaster.demo@example.com';
    final userName = (isSpecialCase || isChipeno) ? user.name : user.name.toLowerCase();
    final userPhoto = user.photoPath ?? 'assets/images/vithuto_avatar.png';
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      extendBody: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Navy Header Bar (Branding)
          Container(
            color: const Color(0xFF2F405A),
            padding: EdgeInsets.only(
              top: topPadding > 0 ? topPadding + 10 : 36,
              left: 20,
              right: 20,
              bottom: 14,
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

          // Main Scrollable Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 180),
              children: [
                // Greeting and Title Row with Profile Picture
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hey $userName 👋',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'View Notices',
                            style: TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFE2E8F0),
                      ),
                      child: ClipOval(
                        child: userPhoto.startsWith('http')
                            ? Image.network(
                                userPhoto,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  child: const Icon(
                                    Icons.person,
                                    color: AppColors.primary,
                                    size: 34,
                                  ),
                                ),
                              )
                            : Image.asset(
                                userPhoto,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  child: const Icon(
                                    Icons.person,
                                    color: AppColors.primary,
                                    size: 34,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Search Bar
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.trim().toLowerCase();
                      });
                    },
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.search,
                        color: Color(0xFF6B7280),
                        size: 22,
                      ),
                      hintText: 'Search',
                      hintStyle: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        color: Color(0xFF9CA3AF),
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Tab Switcher Buttons (Self vs Colleagues) shown for school roles (Teacher, Vice Principal, Headmaster, Principal),
                // hidden for Center Superintendent and Board/Officer roles.
                if (showColleaguesTab) ...[
                  Row(
                    children: [
                      // Self Tab Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTab = 'Self';
                            });
                          },
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: _selectedTab == 'Self'
                                  ? const Color(0xFF2F405A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _selectedTab == 'Self'
                                    ? const Color(0xFF2F405A)
                                    : const Color(0xFFE5E7EB),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x06000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                'Self',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedTab == 'Self'
                                      ? Colors.white
                                      : const Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Colleagues Tab Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTab = 'Colleagues';
                            });
                          },
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: _selectedTab == 'Colleagues'
                                  ? const Color(0xFF2F405A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _selectedTab == 'Colleagues'
                                    ? const Color(0xFF2F405A)
                                    : const Color(0xFFE5E7EB),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x06000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                'Colleagues',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedTab == 'Colleagues'
                                      ? Colors.white
                                      : const Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // Content View depending on active tab
                if (_selectedTab == 'Self') ...[
                  if (_selfNotices.isEmpty)
                    _buildEmptyStateCard()
                  else
                    ..._selfNotices
                        .where((n) =>
                            _searchQuery.isEmpty ||
                            n.message.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            n.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            n.date.toLowerCase().contains(_searchQuery.toLowerCase()))
                        .map((n) => _buildNoticeCard(n, isSelfCard: true)),
                ] else ...[
                  // Filtered colleagues notices
                  ..._filteredColleaguesNotices.map((n) => _buildNoticeCard(n)),
                  if (_filteredColleaguesNotices.isEmpty) _buildEmptySearchState(),
                ],
                const SizedBox(height: 180),
              ],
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

  List<NoticeItem> get _filteredColleaguesNotices {
    if (_searchQuery.isEmpty) {
      return _colleagueNotices;
    }
    return _colleagueNotices.where((n) {
      return n.teacherName.toLowerCase().contains(_searchQuery) ||
          n.subject.toLowerCase().contains(_searchQuery) ||
          n.message.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  /// Empty state card matching Screenshot 1 (assets_empty.gif)
  Widget _buildEmptyStateCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Image.asset(
          'assets/images/assets_empty.gif',
          height: 260,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_outlined, size: 64, color: Color(0xFF9CA3AF)),
              SizedBox(height: 12),
              Text(
                'No notices found',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Center(
        child: Text(
          'No matching notices found',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            color: Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  Future<void> _showBankDetailsDialog(NoticeItem notice) async {
    final accNoController = TextEditingController(text: notice.accountNumber);
    final ifscController = TextEditingController(text: notice.ifsc);
    final holderController = TextEditingController(
      text: notice.accountName.isNotEmpty
          ? notice.accountName
          : AuthService.currentUser.name.toUpperCase(),
    );
    final upiController = TextEditingController(text: notice.upi);

    await showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Bank Details',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2229),
                  ),
                ),
                const SizedBox(height: 16),
                _buildBankField('Account Number', accNoController),
                const SizedBox(height: 14),
                _buildBankField('IFSC', ifscController),
                const SizedBox(height: 14),
                _buildBankField('Account Holder', holderController),
                const SizedBox(height: 14),
                _buildBankField('UPI', upiController),
                const SizedBox(height: 20),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2F405A),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      final accNo = accNoController.text.trim();
                      final ifsc = ifscController.text.trim();
                      final holder = holderController.text.trim();
                      final upi = upiController.text.trim();

                      setState(() {
                        notice.accountNumber = accNo;
                        notice.ifsc = ifsc;
                        notice.accountName = holder;
                        notice.upi = upi;
                        notice.isAccepted = true;
                      });

                      if (FirebaseService.isAvailable) {
                        await FirebaseService.updateRequestBankDetails(
                          notice.id,
                          {
                            'accountNumber': accNo,
                            'ifsc': ifsc,
                            'accountName': holder,
                            'upi': upi,
                            'status': 'Accepted',
                          },
                        ).catchError((_) {});
                      }

                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Bank details submitted & notice accepted'),
                          backgroundColor: Color(0xFF059669),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: const Text(
                      'Submit & Accept',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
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

  Widget _buildBankField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E2229),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.5,
            color: Color(0xFF1E2229),
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2F405A), width: 1.4),
            ),
          ),
        ),
      ],
    );
  }

  /// Notice card matching Screenshot 2 (with slanted ribbon on Colleagues tab,
  /// and clean card with View Bank Details on Self tab matching media_1796160328294_225e0334.jpg)
  Widget _buildNoticeCard(NoticeItem notice, {bool isSelfCard = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Teacher Tag attached to top-right (Colleagues tab only)
          if (!isSelfCard)
            Align(
              alignment: Alignment.topRight,
              child: ClipPath(
                clipper: _SlantedTabClipper(),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 8, 20, 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2F405A),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Text(
                    notice.teacherName,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

          // Main Card Body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notice Message
                Text(
                  notice.message,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F2942),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),

                // Date
                Text(
                  notice.date,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const SizedBox(height: 4),

                // Subject
                Row(
                  children: [
                    const Text(
                      'Subject: ',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    Text(
                      notice.subject,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Action Buttons: Accepted, View Bank Details (on Self), & View File
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    // Accepted / Accept Button
                    InkWell(
                      onTap: () {
                        setState(() {
                          notice.isAccepted = !notice.isAccepted;
                        });
                        if (FirebaseService.isAvailable) {
                          FirebaseService.updateRequestBankDetails(
                            notice.id,
                            {'status': notice.isAccepted ? 'Accepted' : 'Pending'},
                          ).catchError((_) {});
                        }
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              notice.isAccepted
                                  ? 'Notice accepted for ${notice.teacherName}'
                                  : 'Notice marked as pending for ${notice.teacherName}',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: BoxDecoration(
                          color: notice.isAccepted
                              ? const Color(0xFFE6FDF4)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: notice.isAccepted
                                ? const Color(0xFF34D399)
                                : const Color(0xFFD1D5DB),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              notice.isAccepted ? 'Accepted' : 'Accept',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: notice.isAccepted
                                    ? const Color(0xFF059669)
                                    : const Color(0xFF4B5563),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (isSelfCard)
                      InkWell(
                        onTap: () => _showBankDetailsDialog(notice),
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBF2FF),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: const Color(0xFF2F405A),
                              width: 1.2,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View Bank Details',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2F405A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // View File Button (PDF Redirection)
                    InkWell(
                      onTap: () => _openPdf(notice.pdfUrl),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF2FF),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xFF2F405A),
                            width: 1.2,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View File',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2F405A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom clipper for the slanted top-right teacher ribbon
class _SlantedTabClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(22, 0); // Slanted left start
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
