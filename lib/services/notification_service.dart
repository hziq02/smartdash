import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../telegram_notification_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  bool _isInitialized = false;

  // Notification channels for Android
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'smartdash_alerts',
    'SmartDash Alerts',
    description: 'Environmental sensor alerts and notifications',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
    showBadge: true,
  );

  static const AndroidNotificationChannel _backgroundChannel =
      AndroidNotificationChannel(
        'smartdash_background',
        'SmartDash Background',
        description: 'Background sensor monitoring notifications',
        importance: Importance.defaultImportance,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      );

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize local notifications
    await _initializeLocalNotifications();

    _isInitialized = true;
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels for Android
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_backgroundChannel);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle local notification tap
    debugPrint('Local notification tapped: ${response.payload}');
    // Navigate to appropriate screen based on payload
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'smartdash_alerts',
          'SmartDash Alerts',
          channelDescription: 'Environmental sensor alerts and notifications',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          enableVibration: true,
          playSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  // Method to show sensor alerts with severity levels
  Future<void> showSensorAlert({
    required SensorType sensorType,
    required double value,
    required String unit,
    String? customMessage,
  }) async {
    debugPrint(
      'showSensorAlert called for ${sensorType.displayName} = $value $unit',
    );

    // Check if notifications are enabled
    final notificationsEnabled = await areNotificationsEnabled();
    debugPrint('Notifications enabled: $notificationsEnabled');

    if (!notificationsEnabled) {
      debugPrint('Notifications disabled, returning early');
      return;
    }

    // Determine severity and message
    String title;
    String body;

    if (customMessage != null) {
      title = customMessage;
      body =
          '${sensorType.displayName} level is ${value.toStringAsFixed(1)} $unit';
    } else {
      // Determine severity based on value
      String severity;
      if (sensorType == SensorType.co2) {
        if (value > 6000) {
          severity = 'CRITICAL';
          title = '🚨 CRITICAL: CO₂ Level Above 6000 ppm! Severe Damage Risk!';
        } else if (value > 2000) {
          severity = 'CRITICAL';
          title = '🚨 CRITICAL: CO₂ Level Above 2000 ppm! Stress Risk!';
        } else if (value > 1200) {
          severity = 'DANGER';
          title = '⚠️ DANGER: CO₂ Level 1200–2000 ppm';
        } else if (value > 800) {
          severity = 'WARNING';
          title = '⚠️ WARNING: CO₂ Level 800–1200 ppm';
        } else {
          severity = 'INFO';
          title = 'ℹ️ CO₂ Level Safe';
        }
      } else if (sensorType == SensorType.temperature) {
        if (value > 35) {
          severity = 'CRITICAL';
          title = '🚨 CRITICAL: Temperature Above 35°C!';
        } else if (value < 15) {
          severity = 'CRITICAL';
          title = '🚨 CRITICAL: Temperature Below 15°C!';
        } else if (value > 30 && value <= 35) {
          severity = 'DANGER';
          title = '⚠️ DANGER: Temperature 30–35°C (Bolting Risk)';
        } else if (value >= 15 && value < 18) {
          severity = 'DANGER';
          title = '⚠️ DANGER: Temperature 15–18°C';
        } else if (value > 25 && value <= 30) {
          severity = 'WARNING';
          title = '⚠️ WARNING: Temperature 25–30°C';
        } else {
          severity = 'INFO';
          title = 'ℹ️ Temperature Safe';
        }
      } else {
        // humidity
        if (value > 90) {
          severity = 'CRITICAL';
          title = '🚨 CRITICAL: Humidity Above 90%! Fungal Risk!';
        } else if (value < 40) {
          severity = 'CRITICAL';
          title = '🚨 CRITICAL: Humidity Below 40%! Water Stress!';
        } else if ((value >= 40 && value < 50) || (value > 70 && value <= 90)) {
          severity = 'DANGER';
          title = '⚠️ DANGER: Humidity 40–50% or 70–90%';
        } else if ((value > 70 && value <= 72) || (value >= 48 && value < 50)) {
          severity = 'WARNING';
          title = '⚠️ WARNING: Humidity just above 70% or just below 50%';
        } else {
          severity = 'INFO';
          title = 'ℹ️ Humidity Safe';
        }
      }

      body =
          '${sensorType.displayName} level is ${value.toStringAsFixed(1)} $unit\nSeverity: $severity';
    }

    debugPrint('Notification title: $title');
    debugPrint('Notification body: $body');

    // Show local notification
    try {
      await _showLocalNotification(
        title: title,
        body: body,
        payload: 'sensor_alert_${sensorType.name}',
      );
      debugPrint('Local notification sent successfully');
    } catch (e) {
      debugPrint('Failed to send local notification: $e');
    }

    // Send Telegram notification
    try {
      // Check if Telegram notifications are enabled
      final telegramEnabled = await areTelegramNotificationsEnabled();
      if (!telegramEnabled) {
        debugPrint('📱 Telegram: Notifications disabled in settings');
        return;
      }

      final telegramSuccess =
          await TelegramNotificationService.sendNotification(
            '$title\n$body\n\nTime: ${DateTime.now().toString()}',
          );

      if (telegramSuccess) {
        debugPrint('✅ Telegram notification sent successfully');
      } else {
        debugPrint(
          '❌ Telegram notification failed - check debug logs for details',
        );
      }
    } catch (e) {
      debugPrint('❌ Telegram notification exception: $e');
    }
  }

  // Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  // Enable/disable notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
  }

  // Check if Telegram notifications are enabled
  Future<bool> areTelegramNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('telegram_notifications_enabled') ?? true;
  }
}
