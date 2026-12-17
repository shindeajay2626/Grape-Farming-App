import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance =
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();

    tz.setLocalLocation(
      tz.getLocation('Asia/Kolkata'),
    );

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings();

    const InitializationSettings settings =
    InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
    );

    _initialized = true;

    debugPrint('NOTIFICATION SERVICE: INITIALIZED');
  }

  Future<void> requestPermission() async {
    await initialize();

    final AndroidFlutterLocalNotificationsPlugin? android =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final bool? androidPermission =
    await android?.requestNotificationsPermission();

    debugPrint(
      'ANDROID NOTIFICATION PERMISSION: $androidPermission',
    );

    final IOSFlutterLocalNotificationsPlugin? ios =
    _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final bool? iosPermission =
    await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'IOS NOTIFICATION PERMISSION: $iosPermission',
    );
  }

  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    await initialize();

    final DateTime now = DateTime.now();

    debugPrint(
      'REMINDER REQUESTED: id=$id, dateTime=$dateTime, now=$now',
    );

    if (dateTime.isBefore(now)) {
      debugPrint(
        'REMINDER NOT SCHEDULED: selected date/time is in the past.',
      );
      return;
    }

    final tz.TZDateTime scheduledDate =
    tz.TZDateTime.from(
      dateTime,
      tz.local,
    );

    debugPrint(
      'REMINDER SCHEDULED TIME: $scheduledDate',
    );

    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'spray_reminders',
      'Spray Reminders',
      channelDescription:
      'Grape farming spray reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails =
    DarwinNotificationDetails();

    const NotificationDetails details =
    NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
    );

    debugPrint(
      'REMINDER ZONEDSCHEDULE COMPLETED: id=$id',
    );

    final List<PendingNotificationRequest> pending =
    await _notifications.pendingNotificationRequests();

    debugPrint(
      'PENDING NOTIFICATIONS COUNT: ${pending.length}',
    );

    for (final PendingNotificationRequest notification
    in pending) {
      debugPrint(
        'PENDING: id=${notification.id}, '
            'title=${notification.title}',
      );
    }
  }

  Future<void> cancelReminder(int id) async {
    await initialize();

    await _notifications.cancel(id);

    debugPrint(
      'REMINDER CANCELLED: id=$id',
    );
  }

  Future<void> cancelAll() async {
    await initialize();

    await _notifications.cancelAll();

    debugPrint(
      'ALL REMINDERS CANCELLED',
    );
  }
}