import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

class BackgroundService {
  static Timer? _periodicTimer;
  static bool _isRunning = false;

  // Duplicate prevention for background notifications
  static final Map<String, DateTime> _lastBackgroundNotificationTimes = {};
  static const Duration _backgroundNotificationCooldown = Duration(
    minutes: 10,
  ); // Longer cooldown for background

  // Initialize background service
  static Future<void> initialize() async {
    // Check if background tasks should be enabled
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('background_tasks_enabled') ?? false;

    if (enabled) {
      await startPeriodicTask();
    }
  }

  // Start periodic background task
  static Future<void> startPeriodicTask() async {
    if (_isRunning) return;

    _isRunning = true;

    // Check sensor data immediately
    await _checkSensorData();

    // Set up periodic checking every 15 minutes
    _periodicTimer = Timer.periodic(const Duration(minutes: 15), (timer) async {
      await _checkSensorData();
    });

    // Save state
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('background_tasks_enabled', true);
  }

  // Stop background task
  static Future<void> stopPeriodicTask() async {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _isRunning = false;

    // Save state
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('background_tasks_enabled', false);
  }

  // Check if background tasks are enabled
  static Future<bool> areBackgroundTasksEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('background_tasks_enabled') ?? false;
  }

  // Enable/disable background tasks
  static Future<void> setBackgroundTasksEnabled(bool enabled) async {
    if (enabled) {
      await startPeriodicTask();
    } else {
      await stopPeriodicTask();
    }
  }

  // Check if service is currently running
  static bool get isRunning => _isRunning;

  /// Check if background notification should be sent (duplicate prevention)
  static bool _shouldSendBackgroundNotification(
    String sensorType,
    String severity,
  ) {
    final now = DateTime.now();
    final notificationKey = '${sensorType}_${severity}_background';

    // Check if we've sent this background notification recently
    final lastNotificationTime =
        _lastBackgroundNotificationTimes[notificationKey];
    if (lastNotificationTime != null) {
      final timeSinceLastNotification = now.difference(lastNotificationTime);
      if (timeSinceLastNotification < _backgroundNotificationCooldown) {
        debugPrint(
          '⚠️ Background duplicate prevention: $sensorType $severity notification blocked (${timeSinceLastNotification.inMinutes}m ago)',
        );
        return false;
      }
    }

    // Update last notification time
    _lastBackgroundNotificationTimes[notificationKey] = now;
    debugPrint('✅ Background notification allowed: $sensorType $severity');
    return true;
  }

  /// Clear background notification history
  static void clearBackgroundNotificationHistory() {
    _lastBackgroundNotificationTimes.clear();
    debugPrint('🗑️ Background notification history cleared');
  }
}

// Check sensor data and trigger notifications if needed
Future<void> _checkSensorData() async {
  try {
    final database = FirebaseDatabase.instance.ref();

    // Get the latest sensor data
    final snapshot =
        await database.child('sensor_data').orderByKey().limitToLast(1).get();

    if (!snapshot.exists) return;

    final data = snapshot.value as Map<dynamic, dynamic>;
    final latestEntry = data.values.first as Map<dynamic, dynamic>;

    // Check thresholds and trigger notifications immediately
    final alerts = <Map<String, dynamic>>[];

    if (latestEntry.containsKey('co2')) {
      final co2Value = (latestEntry['co2'] as num).toDouble();
      if (co2Value > 6000) {
        alerts.add({
          'type': 'co2',
          'value': co2Value,
          'unit': 'ppm',
          'severity': 'CRITICAL',
          'message':
              '🚨 CRITICAL: CO₂ Level Above 6000 ppm! Severe Damage Risk!',
        });
      } else if (co2Value > 2000) {
        alerts.add({
          'type': 'co2',
          'value': co2Value,
          'unit': 'ppm',
          'severity': 'CRITICAL',
          'message': '🚨 CRITICAL: CO₂ Level Above 2000 ppm! Stress Risk!',
        });
      } else if (co2Value > 1200) {
        alerts.add({
          'type': 'co2',
          'value': co2Value,
          'unit': 'ppm',
          'severity': 'DANGER',
          'message': '⚠️ DANGER: CO₂ Level 1200–2000 ppm',
        });
      } else if (co2Value > 800) {
        alerts.add({
          'type': 'co2',
          'value': co2Value,
          'unit': 'ppm',
          'severity': 'WARNING',
          'message': '⚠️ WARNING: CO₂ Level 800–1200 ppm',
        });
      }
    }

    if (latestEntry.containsKey('temperature')) {
      final tempValue = (latestEntry['temperature'] as num).toDouble();
      if (tempValue > 35) {
        alerts.add({
          'type': 'temperature',
          'value': tempValue,
          'unit': '°C',
          'severity': 'CRITICAL',
          'message': '🚨 CRITICAL: Temperature Above 35°C!',
        });
      } else if (tempValue < 15) {
        alerts.add({
          'type': 'temperature',
          'value': tempValue,
          'unit': '°C',
          'severity': 'CRITICAL',
          'message': '🚨 CRITICAL: Temperature Below 15°C!',
        });
      } else if (tempValue > 30 && tempValue <= 35) {
        alerts.add({
          'type': 'temperature',
          'value': tempValue,
          'unit': '°C',
          'severity': 'DANGER',
          'message': '⚠️ DANGER: Temperature 30–35°C (Bolting Risk)',
        });
      } else if (tempValue >= 15 && tempValue < 18) {
        alerts.add({
          'type': 'temperature',
          'value': tempValue,
          'unit': '°C',
          'severity': 'DANGER',
          'message': '⚠️ DANGER: Temperature 15–18°C',
        });
      } else if (tempValue > 25 && tempValue <= 30) {
        alerts.add({
          'type': 'temperature',
          'value': tempValue,
          'unit': '°C',
          'severity': 'WARNING',
          'message': '⚠️ WARNING: Temperature 25–30°C',
        });
      }
    }

    if (latestEntry.containsKey('humidity')) {
      final humidityValue = (latestEntry['humidity'] as num).toDouble();
      if (humidityValue > 90) {
        alerts.add({
          'type': 'humidity',
          'value': humidityValue,
          'unit': '%',
          'severity': 'CRITICAL',
          'message': '🚨 CRITICAL: Humidity Above 90%! Fungal Risk!',
        });
      } else if (humidityValue < 40) {
        alerts.add({
          'type': 'humidity',
          'value': humidityValue,
          'unit': '%',
          'severity': 'CRITICAL',
          'message': '🚨 CRITICAL: Humidity Below 40%! Water Stress!',
        });
      } else if ((humidityValue >= 40 && humidityValue < 50) ||
          (humidityValue > 70 && humidityValue <= 90)) {
        alerts.add({
          'type': 'humidity',
          'value': humidityValue,
          'unit': '%',
          'severity': 'DANGER',
          'message': '⚠️ DANGER: Humidity 40–50% or 70–90%',
        });
      } else if ((humidityValue > 70 && humidityValue <= 72) ||
          (humidityValue >= 48 && humidityValue < 50)) {
        alerts.add({
          'type': 'humidity',
          'value': humidityValue,
          'unit': '%',
          'severity': 'WARNING',
          'message': '⚠️ WARNING: Humidity just above 70% or just below 50%',
        });
      }
    }

    // Show notifications for each alert (with duplicate prevention)
    for (final alert in alerts) {
      final sensorType = alert['type'] as String;
      final severity = alert['severity'] as String;

      // Check duplicate prevention before sending background notification
      if (BackgroundService._shouldSendBackgroundNotification(
        sensorType,
        severity,
      )) {
        await _showBackgroundNotification(alert);
        debugPrint('🔔 Background notification sent: $sensorType $severity');
      } else {
        debugPrint('🚫 Background notification blocked: $sensorType $severity');
      }
    }
  } catch (e) {
    // Handle errors silently in background
    debugPrint('Background service error: $e');
  }
}

// Show background notification
Future<void> _showBackgroundNotification(Map<String, dynamic> alert) async {
  final FlutterLocalNotificationsPlugin localNotifications =
      FlutterLocalNotificationsPlugin();

  // Initialize notifications if not already done
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await localNotifications.initialize(initializationSettings);

  // Create notification channel
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'smartdash_background',
    'SmartDash Background',
    description: 'Background sensor monitoring notifications',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
    showBadge: true,
  );

  await localNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  // Show notification
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
        'smartdash_background',
        'SmartDash Background',
        channelDescription: 'Background sensor monitoring notifications',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
      );

  const NotificationDetails platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
  );

  await localNotifications.show(
    DateTime.now().millisecondsSinceEpoch.remainder(100000),
    'SmartDash Alert',
    alert['message'],
    platformChannelSpecifics,
    payload: 'sensor_alert_${alert['type']}',
  );
}
