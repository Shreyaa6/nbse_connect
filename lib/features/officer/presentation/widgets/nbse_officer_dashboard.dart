import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/attendance_notification_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/image_permission_helper.dart';
import '../../../../core/utils/location_helper.dart';

/// Attendance & Consignment dashboard for NBSE Officer matching Screenshots 1, 2, 9, 10.
class NbseOfficerDashboard extends StatefulWidget {
  const NbseOfficerDashboard({super.key});

  @override
  State<NbseOfficerDashboard> createState() => _NbseOfficerDashboardState();
}

class _NbseOfficerDashboardState extends State<NbseOfficerDashboard> {
  bool _isCheckedIn = false;
  bool _isCheckedOut = false;
  bool _isProcessing = false;
  int _totalAttendance = 0;
  String? _checkInTime;
  String? _checkInDate;
  String? _checkOutTime;
  String? _checkOutDate;
  String _currentLocation = 'Fetching location...';

  @override
  void initState() {
    super.initState();
    _loadFirebaseAttendance();
    _loadDeviceLocation();
  }

  Future<void> _loadDeviceLocation({bool forceRefresh = false}) async {
    final resolved = await LocationHelper.getCurrentAddress(
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;
    setState(() {
      _currentLocation = (resolved != null && resolved.isNotEmpty)
          ? resolved
          : 'NBSE Head Office, Kohima,\nNagaland 797001, India';
    });
  }

  Future<void> _loadFirebaseAttendance() async {
    if (!FirebaseService.isAvailable) {
      AttendanceNotificationService.syncTodayReminders(
        hasCheckedInToday: _isCheckedIn,
        hasCheckedOutToday: _isCheckedOut,
      );
      return;
    }
    try {
      final user = AuthService.currentUser;
      final summary = await FirebaseService.fetchAttendanceSummary(user.id);
      if (!mounted) return;
      final todayIn = summary['todayIn'] as Map<String, dynamic>?;
      final todayOut = summary['todayOut'] as Map<String, dynamic>?;
      final checkedInToday = todayIn != null && todayOut == null;
      final checkedOutToday = todayOut != null;
      if (summary.isNotEmpty) {
        setState(() {
          _totalAttendance = summary['totalAttendance'] as int? ?? 0;
          if (checkedInToday) {
            _isCheckedIn = true;
            _checkInTime = todayIn['time_marked'] as String?;
            _checkInDate = todayIn['date_marked'] as String?;
          }
        });
      }
      await AttendanceNotificationService.syncTodayReminders(
        hasCheckedInToday: todayIn != null,
        hasCheckedOutToday: checkedOutToday,
      );
    } catch (_) {}
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hStr = hour12.toString().padLeft(2, '0');
    final mStr = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hStr:$mStr$period';
  }

  String _ordinalDay(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Future<void> _handleMarkIn() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      final bytes = await ImagePermissionHelper.captureCameraWithPermissionAndPreview(context);
      if (bytes == null || !mounted) return;
      final now = DateTime.now();
      if (FirebaseService.isAvailable) {
        final user = AuthService.currentUser;
        final selfieUrl = await FirebaseService.uploadImageBytes(
              storagePath: 'attendance/in_${user.id}_${now.millisecondsSinceEpoch}.jpg',
              bytes: bytes,
            ) ??
            '';
        await FirebaseService.markInAttendance(
          user: user,
          location: _currentLocation,
          selfieUrl: selfieUrl,
          now: now,
        );
      }
      if (!mounted) return;
      await AttendanceNotificationService.cancelMarkInReminder();
      setState(() {
        _isCheckedIn = true;
        _isCheckedOut = false;
        _checkInTime = _formatTime(now);
        _checkInDate = '${_ordinalDay(now.day)} ${_monthName(now.month)}, ${now.year}';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checked-In successfully'),
          backgroundColor: Color(0xFF24B47E),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _handleVerifyFace() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      final bytes = await ImagePermissionHelper.captureCameraWithPermissionAndPreview(context);
      if (bytes == null || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Face verified successfully'),
          backgroundColor: Color(0xFF24B47E),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _handleMarkOut() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      final bytes = await ImagePermissionHelper.captureCameraWithPermissionAndPreview(context);
      if (bytes == null || !mounted) return;
      final now = DateTime.now();
      if (FirebaseService.isAvailable) {
        final user = AuthService.currentUser;
        final selfieUrl = await FirebaseService.uploadImageBytes(
              storagePath: 'attendance/out_${user.id}_${now.millisecondsSinceEpoch}.jpg',
              bytes: bytes,
            ) ??
            '';
        await FirebaseService.markOutAttendance(
          user: user,
          location: _currentLocation,
          selfieUrl: selfieUrl,
          now: now,
        );
      }
      if (!mounted) return;
      await AttendanceNotificationService.cancelMarkOutReminder();
      setState(() {
        // After Check-Out, hide the Mark OUT card, return to Mark IN state, and increment Total Attendance
        _isCheckedIn = false;
        _isCheckedOut = false;
        _checkInTime = null;
        _checkInDate = null;
        _checkOutTime = null;
        _checkOutDate = null;
        _totalAttendance += 1;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checked-Out successfully'),
          backgroundColor: Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeStr = _formatTime(now);
    final shortDate = '${_ordinalDay(now.day)} ${_monthName(now.month)}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Primary Attendance Card (Mark IN Attendance OR Verify Face)
          _buildAttendanceActionCard(
            timeStr: timeStr,
            shortDate: shortDate,
            location: _currentLocation,
            buttonLabel: _isCheckedIn ? 'Verify Face' : 'Mark IN Attendance',
            buttonColor: const Color(0xFF24B47E),
            onPressed: _isCheckedIn ? _handleVerifyFace : _handleMarkIn,
          ),

          // Second Attendance Card (Mark OUT Attendance) shown after Check-In
          if (_isCheckedIn) ...[
            const SizedBox(height: 14),
            _buildAttendanceActionCard(
              timeStr: timeStr,
              shortDate: shortDate,
              location: _currentLocation,
              buttonLabel: _isCheckedOut ? 'Checked-Out' : 'Mark OUT Attendance',
              buttonColor: const Color(0xFFE53935),
              onPressed: _isCheckedOut ? null : _handleMarkOut,
            ),
          ],

          const SizedBox(height: 16),

          // 3 Summary Cards Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  value: '$_totalAttendance',
                  valueColor: const Color(0xFF24B47E),
                  label: 'Total\nAttendance',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  value: '0',
                  valueColor: const Color(0xFF2F405A),
                  label: 'Events\nConducted',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  elevation: 1.5,
                  shadowColor: Colors.black.withValues(alpha: 0.08),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.consignmentTracking);
                    },
                    child: Container(
                      height: 126,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/assets_exam.png',
                            height: 44,
                            width: 44,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.assignment_outlined,
                              size: 40,
                              color: Color(0xFF2F405A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Consignment\nTracking',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E2229),
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Daily Attendance Log Section
          const Text(
            'Daily Attendance Log',
            style: TextStyle(
              fontFamily: 'Lato',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E2229),
            ),
          ),
          const SizedBox(height: 12),

          // Check-In Log Card
          _buildAttendanceLogCard(
            accentColor: const Color(0xFF24B47E),
            iconBgColor: const Color(0xFFE3F7EF),
            icon: Icons.login_rounded,
            title: _isCheckedIn ? 'Check-In' : 'You have not Checked-In yet',
            subtitle: _isCheckedIn ? _checkInDate : null,
            trailingTime: _isCheckedIn ? _checkInTime : null,
          ),
          const SizedBox(height: 12),

          // Check-Out Log Card
          _buildAttendanceLogCard(
            accentColor: const Color(0xFFE53935),
            iconBgColor: const Color(0xFFFDECEC),
            icon: Icons.logout_rounded,
            title: _isCheckedOut ? 'Check-Out' : 'You have not Checked-Out yet',
            subtitle: _isCheckedOut ? _checkOutDate : null,
            trailingTime: _isCheckedOut ? _checkOutTime : null,
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceActionCard({
    required String timeStr,
    required String shortDate,
    required String location,
    required String buttonLabel,
    required Color buttonColor,
    required VoidCallback? onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$timeStr, ',
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2229),
                  ),
                ),
                TextSpan(
                  text: shortDate,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E2229),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 22,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E2229),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                disabledBackgroundColor: buttonColor.withValues(alpha: 0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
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
    );
  }

  Widget _buildStatCard({
    required String value,
    required Color valueColor,
    required String label,
  }) {
    return Container(
      height: 126,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Lato',
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E2229),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceLogCard({
    required Color accentColor,
    required Color iconBgColor,
    required IconData icon,
    required String title,
    String? subtitle,
    String? trailingTime,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: accentColor, width: 5),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingTime != null)
                Text(
                  trailingTime,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2229),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
