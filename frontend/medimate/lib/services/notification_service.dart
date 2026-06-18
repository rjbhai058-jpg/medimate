import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings);

    const AndroidNotificationChannel medicationChannel =
        AndroidNotificationChannel(
          'medication_channel',
          'Medication Reminders',
          description: 'Medication reminder notifications',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(medicationChannel);
    _initialized = true;
  }

  static Future<void> requestPermissions() async {
    final status = await Permission.notification.request();

    print("NOTIFICATION STATUS = $status");
  }

  static Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'medication_channel',
          'Medication Reminders',
          channelDescription: 'Medication reminder notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      1,
      '💊 Medication Reminder',
      'Time to take your medicine',
      details,
    );
  }

  static Future<void> testScheduledNotification() async {
    final scheduledTime = DateTime.now().add(const Duration(seconds: 10));

    await _notifications.zonedSchedule(
      999,
      'TEST SCHEDULE',
      'Notification fired successfully',
      tz.TZDateTime.from(scheduledTime, tz.getLocation('Asia/Karachi')),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medication_channel',
          'Medication Reminders',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.alarmClock,
    );

    print("Scheduled");
  }

  static Future<void> scheduleMedicationNotifications({
    required String medicineName,
    required String dosage,
    required List<String> scheduleTimes,
    required DateTime startDate,
    required int durationDays,
  }) async {
    // Ensure service is initialized and notification permission is granted before scheduling
    if (!_initialized) {
      try {
        await init();
      } catch (e) {
        print('Failed to initialize NotificationService: $e');
        // proceed; scheduling may fail and will be caught below
      }
    }

    // Ensure notification permission is granted before scheduling
    try {
      final status = await Permission.notification.status;

      if (!status.isGranted) {
        final req = await Permission.notification.request();

        if (!req.isGranted) {
          print('Notification permission not granted; skipping scheduling');
          return;
        }
      }
    } catch (e) {
      print('Error checking/requesting notification permission: $e');
      // proceed and attempt scheduling; failures will be caught below
    }

    int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    for (int day = 0; day < durationDays; day++) {
      final medicationDay = startDate.add(Duration(days: day));

      for (final time in scheduleTimes) {
        final parsed = _parseTime(time);

        final scheduledDate = DateTime(
          medicationDay.year,
          medicationDay.month,
          medicationDay.day,
          parsed.hour,
          parsed.minute,
        );

        if (scheduledDate.isBefore(DateTime.now())) {
          continue;
        }

        try {
          await _notifications.zonedSchedule(
            notificationId++,
            '💊 Medication Reminder',
            'Time to take $medicineName ($dosage)',
            tz.TZDateTime.from(scheduledDate, tz.getLocation('Asia/Karachi')),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'medication_channel',
                'Medication Reminders',
                channelDescription: 'Medication reminder notifications',
                importance: Importance.max,
                priority: Priority.high,
                playSound: true,
                enableVibration: true,
                fullScreenIntent: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          );
        } catch (e) {
          // Some Android devices require SCHEDULE_EXACT_ALARM or other permissions
          // Fall back to a less strict scheduling mode and continue.
          print('Failed to schedule exact alarm: $e');

          try {
            await _notifications.zonedSchedule(
              notificationId++,
              '💊 Medication Reminder',
              'Time to take $medicineName ($dosage)',
              tz.TZDateTime.from(scheduledDate, tz.getLocation('Asia/Karachi')),
              const NotificationDetails(
                android: AndroidNotificationDetails(
                  'medication_channel',
                  'Medication Reminders',
                  channelDescription: 'Medication reminder notifications',
                  importance: Importance.max,
                  priority: Priority.high,
                  playSound: true,
                  enableVibration: true,
                  fullScreenIntent: true,
                ),
              ),
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            );
          } catch (e2) {
            print('Failed to schedule notification (fallback): $e2');
          }
        }
      }
    }
  }

  static TimeOfDay _parseTime(String time) {
    final parts = time.split(' ');

    final hourMinute = parts[0].split(':');

    int hour = int.parse(hourMinute[0]);
    int minute = int.parse(hourMinute[1]);

    final period = parts[1];

    if (period == 'PM' && hour != 12) {
      hour += 12;
    }

    if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
