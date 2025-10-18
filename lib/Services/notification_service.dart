import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'medicine_service.dart';
import 'fcm_service.dart';

/// Notification service for scheduling medicine reminders
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FCMService _fcmService = FCMService();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal() {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  }

  Future<void> init() async {
    try {
      // Initialize timezone for Pakistan (PKT - UTC+5)
      // Set local location to Pakistan timezone
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

      const AndroidInitializationSettings androidInitializationSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosInitializationSettings =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: androidInitializationSettings,
            iOS: iosInitializationSettings,
          );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      print('✅ Timezone initialized to Pakistan Standard Time (PKT - UTC+5)');

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'medicine_reminders',
              'Medicine Reminders',
              description: 'Notifications for medicine reminders',
              importance: Importance.high,
              enableVibration: true,
              playSound: true,
            ),
          );

      print('✅ Notification service initialized');
    } catch (e) {
      print('❌ Error initializing notification service: $e');
    }
  }

  Future<void> scheduleMedicineReminders(MedicineData medicine) async {
    try {
      if (!medicine.remindersEnabled) {
        print('⏸️ Reminders disabled for ${medicine.name}');
        return;
      }

      final now = DateTime.now();
      if (medicine.endDate != null && medicine.endDate!.isBefore(now)) {
        print('⏭️ End date is in the past for ${medicine.name}');
        return;
      }

      print(
        '📅 Scheduling reminders for ${medicine.name} (User: ${medicine.userId})',
      );

      final startDate = medicine.startDate ?? now;
      final endDate = medicine.endDate ?? now.add(const Duration(days: 365));

      int dayCount = 0;
      DateTime currentDate = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
      );
      final endDateOnly = DateTime(endDate.year, endDate.month, endDate.day);

      while (currentDate.isBefore(endDateOnly) ||
          currentDate.isAtSameMomentAs(endDateOnly)) {
        for (
          int timeIndex = 0;
          timeIndex < medicine.times.length;
          timeIndex++
        ) {
          final timeStr = medicine.times[timeIndex];
          final timeParts = _parseTime(timeStr);

          if (timeParts != null) {
            final scheduleDate = DateTime(
              currentDate.year,
              currentDate.month,
              currentDate.day,
              timeParts['hour'] as int,
              timeParts['minute'] as int,
            );

            if (scheduleDate.isAfter(now)) {
              final uniqueNotificationId =
                  medicine.id.hashCode + (timeIndex * 1000) + dayCount;

              await _scheduleNotification(
                id: uniqueNotificationId,
                title: '💊 Medicine Reminder',
                body: '${medicine.name} - ${medicine.mealTiming}',
                scheduledDate: scheduleDate,
                payload: medicine.id,
                userId: medicine.userId,
              );
            }
          }
        }

        currentDate = currentDate.add(const Duration(days: 1));
        dayCount++;

        if (dayCount > 365) break;
      }

      // Save reminder schedule to Firestore
      await _saveReminderScheduleToFirestore(medicine);

      print('✅ Scheduled reminders for ${medicine.name}');
    } catch (e) {
      print('❌ Error scheduling reminders: $e');
    }
  }

  Map<String, int>? _parseTime(String timeStr) {
    try {
      timeStr = timeStr.trim();

      if (timeStr.contains(':')) {
        final parts = timeStr.split(':');
        if (parts.length == 2) {
          int hour = int.parse(parts[0].trim());
          int minute = int.parse(
            parts[1].trim().replaceAll(RegExp(r'[^\d]'), ''),
          );

          if (timeStr.contains('PM') || timeStr.contains('pm')) {
            if (hour != 12) hour += 12;
          } else if (timeStr.contains('AM') || timeStr.contains('am')) {
            if (hour == 12) hour = 0;
          }

          return {'hour': hour, 'minute': minute};
        }
      }
    } catch (e) {
      print('❌ Invalid time format: $timeStr');
    }
    return null;
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String payload,
    required String userId,
  }) async {
    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'medicine_reminders',
            'Medicine Reminders',
            channelDescription: 'Notifications for medicine reminders',
            importance: Importance.high,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound('notification'),
            enableVibration: true,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            sound: 'notification.aiff',
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );

      print(
        '✅ Scheduled notification for $title at ${scheduledDate.toString()} (User: $userId)',
      );
    } catch (e) {
      print('❌ Error scheduling notification: $e');
    }
  }

  Future<void> cancelMedicineReminders(String medicineId) async {
    try {
      final pendingNotifications = await _flutterLocalNotificationsPlugin
          .pendingNotificationRequests();

      for (final notification in pendingNotifications) {
        if (notification.payload == medicineId) {
          await _flutterLocalNotificationsPlugin.cancel(notification.id);
        }
      }

      print('🔕 Cancelled reminders for medicine: $medicineId');
    } catch (e) {
      print('❌ Error cancelling reminders: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
      print('🔕 Cancelled all notifications');
    } catch (e) {
      print('❌ Error cancelling all notifications: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    print('📲 Notification tapped: ${notificationResponse.payload}');
  }

  // Save reminder schedule to Firestore for tracking
  Future<void> _saveReminderScheduleToFirestore(MedicineData medicine) async {
    try {
      await _firestore
          .collection('users')
          .doc(medicine.userId)
          .collection('medicines')
          .doc(medicine.id)
          .update({
            'reminderScheduledAt': FieldValue.serverTimestamp(),
            'reminderStatus': 'scheduled',
          });
      print('✅ Reminder schedule saved to Firestore for ${medicine.name}');
    } catch (e) {
      print('❌ Error saving reminder schedule: $e');
    }
  }

  dynamic get currentUser => null;
}
