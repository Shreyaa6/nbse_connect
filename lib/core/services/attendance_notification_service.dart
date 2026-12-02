import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules daily attendance reminders in IST (`Asia/Kolkata`):
/// - 7:00 AM IST: Mark IN Attendance (cancelled if already checked in before 7 AM)
/// - 3:00 PM IST: Mark OUT Attendance (cancelled if already checked out before 3 PM)
class AttendanceNotificationService {
  AttendanceNotificationService._();

  static const int _markInNotificationId = 1001;
  static const int _markOutNotificationId = 1002;
  static const String _channelId = 'nbse_attendance_reminders';
  static const String _channelName = 'Attendance Reminders';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      await _plugin.initialize(initSettings);
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (e) {
      debugPrint('AttendanceNotificationService init skipped: $e');
    }
  }

  /// Syncs the 7:00 AM IST and 3:00 PM IST reminders for attendance-enabled accounts.
  static Future<void> syncTodayReminders({
    required bool hasCheckedInToday,
    required bool hasCheckedOutToday,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return;

    try {
      if (hasCheckedInToday) {
        await cancelMarkInReminder();
      } else {
        await _scheduleDailyIstReminder(
          id: _markInNotificationId,
          hour: 7,
          minute: 0,
          title: 'Mark IN Attendance',
          body: 'Good morning! Please mark your IN attendance for today.',
        );
      }

      if (hasCheckedOutToday) {
        await cancelMarkOutReminder();
      } else {
        await _scheduleDailyIstReminder(
          id: _markOutNotificationId,
          hour: 15,
          minute: 0,
          title: 'Mark OUT Attendance',
          body: 'Reminder: Please mark your OUT attendance for today.',
        );
      }
    } catch (e) {
      debugPrint('AttendanceNotificationService sync error: $e');
    }
  }

  static Future<void> _scheduleDailyIstReminder({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final ist = tz.getLocation('Asia/Kolkata');
    final nowIst = tz.TZDateTime.now(ist);
    var scheduled = tz.TZDateTime(
      ist,
      nowIst.year,
      nowIst.month,
      nowIst.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(nowIst)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Daily 7:00 AM and 3:00 PM IST attendance reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelMarkInReminder() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(_markInNotificationId);
    } catch (_) {}
  }

  static Future<void> cancelMarkOutReminder() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(_markOutNotificationId);
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(_markInNotificationId);
      await _plugin.cancel(_markOutNotificationId);
    } catch (_) {}
  }
}
