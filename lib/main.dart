import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:async';
import 'firebase_options.dart';
import 'homepage.dart';
import 'carbon.dart';
import 'temp.dart';
import 'humidity.dart';
import 'theme_provider.dart';
import 'package:provider/provider.dart';
import 'login_page.dart';
import 'initialize_demo_users.dart';
import 'services/notification_service.dart';
import 'services/background_service.dart';
import 'user_service.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:http/http.dart' as http;

// Notification severity levels
enum NotificationSeverity { none, warning, danger, critical }

// CORE DATA STRUCTURES

// Main data model for sensor readings
class SensorReading {
  final DateTime timestamp;
  final double value;
  final SensorType type;

  SensorReading({
    required this.timestamp,
    required this.value,
    required this.type,
  });

  String get formattedTime => DateFormat('HH:mm', 'ms_MY').format(timestamp);
  String get formattedDate =>
      DateFormat('dd/MM/yyyy', 'ms_MY').format(timestamp);
  String get formattedTimeAndDate => '$formattedTime $formattedDate';

  String get formattedValue {
    switch (type) {
      case SensorType.co2:
        return '${value.toInt()}ppm';
      case SensorType.temperature:
        return '${value.toStringAsFixed(1)}°C';
      case SensorType.humidity:
        return '${value.toInt()}%';
      default:
        throw UnimplementedError();
    }
  }

  // --- UPDATED LOGIC AND INFO FOR SENSOR RANGES ---
  String get statusLabel {
    switch (type) {
      case SensorType.co2:
        if (value <= 800) return 'Green (Safe)';
        if (value <= 1200) return 'Yellow (Warning)';
        if (value <= 2000) return 'Orange (Danger)';
        if (value <= 6000) return 'Red (Critical - Stress)';
        return 'Red (Critical - Damage)';
      case SensorType.temperature:
        if (value >= 15 && value <= 25) return 'Green (Safe)';
        if (value > 25 && value <= 30) return 'Yellow (Warning)';
        if ((value > 30 && value <= 35) || (value >= 15 && value < 18))
          return 'Orange (Danger)';
        return 'Red (Critical)';
      case SensorType.humidity:
        if (value >= 50 && value <= 70) return 'Green (Safe)';
        if ((value > 70 && value <= 90) || (value >= 40 && value < 50))
          return 'Orange (Danger)';
        if ((value > 90) || (value < 40)) return 'Red (Critical)';
        if ((value > 70 && value <= 72) || (value >= 48 && value < 50))
          return 'Yellow (Warning)';
        return 'Yellow (Warning)';
      default:
        throw UnimplementedError();
    }
  }

  String get statusDescription {
    switch (type) {
      case SensorType.co2:
        if (value <= 800) {
          return 'Optimal range for photosynthesis and healthy growth. Ambient air (~400 ppm) is sufficient in open fields. Enrichment up to 800 ppm in greenhouses improves chlorophyll & vitamin C (Chang et al., 2023).';
        } else if (value <= 2000) {
          return 'Elevated CO₂—monitor closely. May enhance growth but could approach stress thresholds if not controlled.';
        } else {
          return 'Risk of physiological stress and leaf damage. Severe stress seen at 6000 ppm (Suharyatun et al., 2024).';
        }
      case SensorType.temperature:
        if (value >= 15 && value <= 25) {
          return 'Ideal for overall growth, prevents bolting. Root-zone should also stay at 25°C for hydroponic systems.';
        } else if (value > 25 && value <= 30) {
          return 'Heat stress likely. Use shading/cooling methods to avoid crop damage.';
        } else {
          return 'High risk of bolting, wilting, and poor leaf quality. Consistent exposure reduces yield significantly (Suharyatun et al., 2024).';
        }
      case SensorType.humidity:
        if (value >= 50 && value <= 70) {
          return 'Optimal for leaf development and disease prevention. Supports healthy transpiration and nutrient uptake.';
        } else if ((value >= 40 && value < 50) || (value > 70 && value <= 90)) {
          return 'Slightly dry or humid—monitor and adjust with misting or ventilation.';
        } else if (value < 40) {
          return '<40%: Water stress, stunted growth.';
        } else {
          return '>90%: High fungal disease risk (e.g., mildew) (Suharyatun et al., 2024).';
        }
      default:
        throw UnimplementedError();
    }
  }

  // --- UPDATED NOTIFICATION LOGIC ---
  bool get requiresNotification {
    switch (type) {
      case SensorType.co2:
        return value > 2000; // Danger level
      case SensorType.temperature:
        return value > 30 || value < 15; // Danger level
      case SensorType.humidity:
        return value < 40 || value > 90; // Danger level
      default:
        throw UnimplementedError();
    }
  }

  bool get requiresWarningNotification {
    switch (type) {
      case SensorType.co2:
        return value > 800 && value <= 1200; // Attention level
      case SensorType.temperature:
        return value > 25 && value <= 30; // Attention level
      case SensorType.humidity:
        return (value > 70 && value <= 72) ||
            (value >= 48 && value < 50); // Attention level
      default:
        throw UnimplementedError();
    }
  }

  bool get requiresSafeNotification {
    switch (type) {
      case SensorType.co2:
        return value <= 800;
      case SensorType.temperature:
        return value >= 15 && value <= 25;
      case SensorType.humidity:
        return value >= 50 && value <= 70;
      default:
        throw UnimplementedError();
    }
  }

  // Get notification severity level
  NotificationSeverity get notificationSeverity {
    if (requiresNotification) {
      return NotificationSeverity.danger;
    } else if (requiresWarningNotification) {
      return NotificationSeverity.warning;
    } else if (requiresSafeNotification) {
      return NotificationSeverity.none;
    } else {
      return NotificationSeverity.none;
    }
  }

  // Get notification message based on severity
  String get notificationMessage {
    switch (type) {
      case SensorType.co2:
        if (value > 6000) {
          return 'CRITICAL: CO₂ concentration is above 6000 ppm! Severe damage risk.\nShut down CO₂ sources and flush with fresh air.\nLeaf damage and plant death likely.';
        } else if (value > 2000) {
          return 'CRITICAL: CO₂ concentration is above 2000 ppm!\nImmediately ventilate the area.\nSevere physiological stress.';
        } else if (value > 1200) {
          return 'DANGER: CO₂ concentration is 1200–2000 ppm.\nReduce CO₂ levels and improve airflow.\nPhotosynthesis stress.';
        } else if (value > 800) {
          return 'WARNING: CO₂ concentration is 800–1200 ppm.\nIncrease ventilation.\nSlower growth may occur.';
        } else {
          return 'CO₂ is in the safe range.';
        }
      case SensorType.temperature:
        if (value > 35) {
          return 'CRITICAL: Temperature is above 35°C!\nSuspend outdoor planting or move to cooler area.\nHigh chance of crop failure.';
        } else if (value < 15) {
          return 'CRITICAL: Temperature is below 15°C!\nMove plants to protected environment.\nSevere stunting or death.';
        } else if (value > 30 && value <= 35) {
          return 'DANGER: Temperature is 30–35°C (bolting risk).\nActivate cooling systems.\nRisk of early flowering and leaf quality drop.';
        } else if (value >= 15 && value < 18) {
          return 'DANGER: Temperature is 15–18°C.\nInsulate or delay planting.\nSlower growth or stress.';
        } else if (value > 25 && value <= 30) {
          return 'WARNING: Temperature is 25–30°C.\nApply shading or mist irrigation.\nMild wilting may occur.';
        } else {
          return 'Temperature is in the safe range.';
        }
      case SensorType.humidity:
        if (value > 90) {
          return 'CRITICAL: Humidity is above 90%! Fungal risk.\nIncrease airflow, avoid overhead watering.\nMildew, rot, and plant diseases.';
        } else if (value < 40) {
          return 'CRITICAL: Humidity is below 40%! Water stress.\nApply misting or shaded irrigation.\nWilting and possible plant death.';
        } else if ((value >= 40 && value < 50) || (value > 70 && value <= 90)) {
          return 'DANGER: Humidity is 40–50% or 70–90%.\nUse humidifiers/dehumidifiers or increase airflow.\nFungal risk or water stress.';
        } else if ((value > 70 && value <= 72) || (value >= 48 && value < 50)) {
          return 'WARNING: Humidity slightly off ideal range.\nAdjust misting or ventilation.\nEarly stress symptoms.';
        } else {
          return 'Humidity is in the safe range.';
        }
      default:
        throw UnimplementedError();
    }
  }

  Color get statusColor {
    switch (type) {
      case SensorType.co2:
        if (value <= 800) {
          return const Color(0xFF4CAF50); // Green
        } else if (value <= 2000) {
          return const Color(0xFFFF9800); // Orange
        } else {
          return const Color(0xFFE53935); // Red
        }
      case SensorType.temperature:
        if (value >= 15 && value <= 25) {
          return const Color(0xFF4CAF50); // Green
        } else if (value > 25 && value <= 30) {
          return const Color(0xFFFF9800); // Orange
        } else {
          return const Color(0xFFE53935); // Red
        }
      case SensorType.humidity:
        if (value >= 50 && value <= 70) {
          return const Color(0xFF4CAF50); // Green
        } else if ((value >= 40 && value < 50) || (value > 70 && value <= 90)) {
          return const Color(0xFFFF9800); // Orange
        } else {
          return const Color(0xFFE53935); // Red
        }
      default:
        throw UnimplementedError();
    }
  }

  // New method to check for critical levels (severe alerts)
  bool get requiresCriticalNotification {
    switch (type) {
      case SensorType.co2:
        return value > 2000; // stress, and >6000 for damage
      case SensorType.temperature:
        return value > 35 || value < 15;
      case SensorType.humidity:
        return value < 40 || value > 90;
      default:
        throw UnimplementedError();
    }
  }

  bool get requiresDangerNotification {
    switch (type) {
      case SensorType.co2:
        return value > 1200 && value <= 2000;
      case SensorType.temperature:
        return (value > 30 && value <= 35) || (value >= 15 && value < 18);
      case SensorType.humidity:
        return (value >= 40 && value < 50) || (value > 70 && value <= 90);
      default:
        throw UnimplementedError();
    }
  }
}

// Enum for sensor types
enum SensorType { co2, temperature, humidity }

extension SensorTypeExtension on SensorType {
  String get displayName {
    switch (this) {
      case SensorType.co2:
        return 'CO₂';
      case SensorType.temperature:
        return 'Temperature';
      case SensorType.humidity:
        return 'Humidity';
    }
  }

  String get unit {
    switch (this) {
      case SensorType.co2:
        return 'ppm';
      case SensorType.temperature:
        return '°C';
      case SensorType.humidity:
        return '%';
    }
  }

  Color get themeColor {
    switch (this) {
      case SensorType.co2:
        return const Color(0xFF1976D2); // Blue (CO2)
      case SensorType.temperature:
        return const Color(0xFFFFA000); // Orange (Temperature)
      case SensorType.humidity:
        return const Color(0xFF00897B); // Teal (Humidity)
    }
  }

  LinearGradient get gradient {
    switch (this) {
      case SensorType.co2:
        return const LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case SensorType.temperature:
        return const LinearGradient(
          colors: [Color(0xFFFFA000), Color(0xFFFFD54F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case SensorType.humidity:
        return const LinearGradient(
          colors: [Color(0xFF00897B), Color(0xFF4DB6AC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  IconData get icon {
    switch (this) {
      case SensorType.co2:
        return Icons.air;
      case SensorType.temperature:
        return Icons.thermostat;
      case SensorType.humidity:
        return Icons.water_drop;
    }
  }
}

class SensorDataRepository with ChangeNotifier {
  static final SensorDataRepository _instance =
      SensorDataRepository._internal();
  factory SensorDataRepository() => _instance;
  SensorDataRepository._internal();

  final Map<SensorType, List<SensorReading>> _readings = {
    SensorType.co2: [],
    SensorType.temperature: [],
    SensorType.humidity: [],
  };

  final List<SensorReading> _notifications = [];
  final ValueNotifier<bool> _newNotification = ValueNotifier<bool>(false);

  // Real-time streaming
  StreamSubscription<DatabaseEvent>? _dataStreamSubscription;
  bool _isStreaming = false;

  // UI update trigger for real-time data
  final ValueNotifier<bool> _dataUpdateTrigger = ValueNotifier<bool>(false);

  // Last update time (in Malaysia timezone)
  DateTime? _lastUpdateTime;

  SensorReading? _currentCo2;
  SensorReading? _currentTemperature;
  SensorReading? _currentHumidity;

  // Duplicate prevention: Track last notification time for each sensor type and severity
  final Map<String, DateTime> _lastNotificationTimes = {};

  // Notification cooldown period (5 minutes)
  static const Duration _notificationCooldown = Duration(minutes: 5);

  // Track deleted notifications to prevent restoration
  final Set<String> _deletedNotificationSignatures = <String>{};

  // Generate a unique signature for a notification
  String _generateNotificationSignature(SensorReading reading) {
    return '${reading.type.name}_${reading.timestamp.millisecondsSinceEpoch}_${reading.value.toStringAsFixed(1)}';
  }

  // Check if a notification was previously deleted
  bool _wasNotificationDeleted(SensorReading reading) {
    final signature = _generateNotificationSignature(reading);
    return _deletedNotificationSignatures.contains(signature);
  }

  // Limit the size of deleted notification tracking to prevent memory issues
  void _limitDeletedNotificationTracking() {
    if (_deletedNotificationSignatures.length > 1000) {
      // Keep only the most recent 500 deleted notifications
      final signatures = _deletedNotificationSignatures.toList();
      _deletedNotificationSignatures.clear();
      _deletedNotificationSignatures.addAll(signatures.skip(500));
      debugPrint('🧹 Limited deleted notification tracking to 500 entries');
    }
  }

  SensorReading? get currentCo2 => _currentCo2;
  SensorReading? get currentTemperature => _currentTemperature;
  SensorReading? get currentHumidity => _currentHumidity;

  List<SensorReading> getReadings(SensorType type) => _readings[type] ?? [];
  List<SensorReading> get notifications => List.unmodifiable(_notifications);
  ValueNotifier<bool> get newNotification => _newNotification;
  ValueNotifier<bool> get dataUpdateTrigger => _dataUpdateTrigger;
  bool get isStreaming => _isStreaming;
  DateTime? get lastUpdateTime => _lastUpdateTime;

  /// Check if notification should be sent (duplicate prevention)
  bool _shouldSendNotification(
    SensorType sensorType,
    NotificationSeverity severity,
  ) {
    final now = DateTime.now();
    final notificationKey = '${sensorType.name}_${severity.name}';

    // Check if we've sent this notification recently
    final lastNotificationTime = _lastNotificationTimes[notificationKey];
    if (lastNotificationTime != null) {
      final timeSinceLastNotification = now.difference(lastNotificationTime);
      if (timeSinceLastNotification < _notificationCooldown) {
        debugPrint(
          '⚠️ Duplicate prevention: ${sensorType.displayName} ${severity.name} notification blocked (${timeSinceLastNotification.inMinutes}m ago)',
        );
        return false;
      }
    }

    // Update last notification time
    _lastNotificationTimes[notificationKey] = now;
    debugPrint(
      '✅ Notification allowed: ${sensorType.displayName} ${severity.name}',
    );
    return true;
  }

  /// Clear notification history (for testing or manual override)
  void clearNotificationHistory() {
    _notifications.clear();
    _newNotification.value = false;
    _deletedNotificationSignatures.clear();
    debugPrint('🧹 Cleared notification history and deleted tracking');
  }

  /// Force send notification (bypass duplicate prevention)
  void forceSendNotification(
    SensorType sensorType,
    NotificationSeverity severity,
  ) {
    final notificationKey = '${sensorType.name}_${severity.name}';
    _lastNotificationTimes.remove(notificationKey); // Remove cooldown
    debugPrint(
      '🚀 Force notification enabled for ${sensorType.displayName} ${severity.name}',
    );
  }

  void addReading(SensorReading reading, {bool generateNotifications = true}) {
    _readings[reading.type]?.add(reading);

    // Check for any notification level immediately when new data arrives
    bool shouldTriggerNotification = false;
    bool isNewestReading = false;

    // Update current reading and notification logic based on timestamp
    switch (reading.type) {
      case SensorType.co2:
        // Check if this is the newest CO2 reading
        if (_currentCo2 == null ||
            reading.timestamp.isAfter(_currentCo2!.timestamp)) {
          _currentCo2 = reading;
          isNewestReading = true;
        }
        break;
      case SensorType.temperature:
        // Check if this is the newest temperature reading
        if (_currentTemperature == null ||
            reading.timestamp.isAfter(_currentTemperature!.timestamp)) {
          _currentTemperature = reading;
          isNewestReading = true;
        }
        break;
      case SensorType.humidity:
        // Check if this is the newest humidity reading
        if (_currentHumidity == null ||
            reading.timestamp.isAfter(_currentHumidity!.timestamp)) {
          _currentHumidity = reading;
          isNewestReading = true;
        }
        break;
    }

    // Debug logging
    debugPrint(
      'New reading: ${reading.type.displayName} = ${reading.value} ${reading.type.unit}',
    );
    debugPrint('Notification severity: ${reading.notificationSeverity}');
    debugPrint('Is newest reading: $isNewestReading');
    debugPrint('Generate notifications: $generateNotifications');

    // Only generate notifications if flag is true (for real-time data, not historical)
    if (generateNotifications &&
        reading.notificationSeverity != NotificationSeverity.none) {
      // Check if this notification was previously deleted
      if (_wasNotificationDeleted(reading)) {
        debugPrint(
          '🚫 Skipping previously deleted notification: ${reading.type.displayName}',
        );
        return;
      }

      _notifications.add(reading);
      debugPrint('Added to notifications list');

      // Check duplicate prevention before triggering notification
      bool shouldSendNotification = _shouldSendNotification(
        reading.type,
        reading.notificationSeverity,
      );

      // Always trigger notification for critical and danger levels (if not blocked by duplicate prevention)
      // Only trigger for warning levels if it's the newest reading and not blocked
      if (shouldSendNotification &&
          (reading.notificationSeverity == NotificationSeverity.critical ||
              reading.notificationSeverity == NotificationSeverity.danger ||
              (reading.notificationSeverity == NotificationSeverity.warning &&
                  isNewestReading))) {
        shouldTriggerNotification = true;
        _newNotification.value = true; // Trigger popup
        debugPrint(
          '🔔 Triggering notification for ${reading.type.displayName} (${reading.notificationSeverity.name})',
        );

        // Trigger push notification immediately
        NotificationService().showSensorAlert(
          sensorType: reading.type,
          value: reading.value,
          unit: reading.type.unit,
          customMessage: reading.notificationMessage,
        );
      } else if (!shouldSendNotification) {
        debugPrint(
          '🚫 Notification blocked by duplicate prevention for ${reading.type.displayName}',
        );
      }
    } else if (!generateNotifications) {
      debugPrint('📚 Historical data - notifications disabled');
    }

    // Maintain notification list size
    if (_notifications.length > 50) {
      _notifications.removeAt(0);
    }

    // Maintain readings list size
    if ((_readings[reading.type]?.length ?? 0) > 100) {
      _readings[reading.type]?.removeAt(0);
    }

    // Update last update time
    _lastUpdateTime = currentMalaysiaTime;

    // Trigger UI update for real-time data
    _dataUpdateTrigger.value = !_dataUpdateTrigger.value;
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    _newNotification.value = false;
    _deletedNotificationSignatures.clear();
    debugPrint('🧹 Cleared all notifications and deleted tracking');
  }

  void deleteNotification(SensorReading notification) {
    // Find the index of the notification to remove
    final index = _notifications.indexWhere(
      (n) =>
          n.timestamp == notification.timestamp &&
          n.value == notification.value &&
          n.type == notification.type,
    );

    if (index != -1) {
      _notifications.removeAt(index);

      // Track this deleted notification to prevent restoration
      final signature = _generateNotificationSignature(notification);
      _deletedNotificationSignatures.add(signature);
      debugPrint('🗑️ Deleted notification tracked: $signature');

      // Limit the size of tracking set
      _limitDeletedNotificationTracking();

      if (_notifications.isEmpty) {
        _newNotification.value = false;
      }
    }
  }

  // Load more historical data on demand
  Future<void> loadMoreHistoricalData() async {
    final database = FirebaseDatabase.instance.ref();
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');

    try {
      // Get the oldest timestamp we have to load data before it
      DateTime? oldestTimestamp;
      for (var readings in _readings.values) {
        if (readings.isNotEmpty) {
          final oldest = readings.first.timestamp;
          if (oldestTimestamp == null || oldest.isBefore(oldestTimestamp)) {
            oldestTimestamp = oldest;
          }
        }
      }

      if (oldestTimestamp == null) return;

      // Load 50 more records before the oldest timestamp
      final oldestKey = DateFormat('yyyyMMddHHmmss').format(oldestTimestamp);
      final snapshot =
          await database
              .child('sensor_data')
              .orderByKey()
              .endBefore(oldestKey)
              .limitToLast(50)
              .get();

      if (!snapshot.exists) return;

      final data = snapshot.value as Map<dynamic, dynamic>;
      final sortedEntries =
          data.entries.toList()..sort((a, b) => a.key.compareTo(b.key));

      for (var entry in sortedEntries) {
        final timestampStr = entry.key as String;
        final values = entry.value as Map<dynamic, dynamic>;
        try {
          final year = int.parse(timestampStr.substring(0, 4));
          final month = int.parse(timestampStr.substring(4, 6));
          final day = int.parse(timestampStr.substring(6, 8));
          final hour = int.parse(timestampStr.substring(8, 10));
          final minute = int.parse(timestampStr.substring(10, 12));
          final second = int.parse(timestampStr.substring(12, 14));
          final utcTimestamp = DateTime.utc(
            year,
            month,
            day,
            hour,
            minute,
            second,
          );
          final malaysiaTimestamp = tz.TZDateTime.from(
            utcTimestamp,
            malaysiaTimeZone,
          );

          if (values.containsKey('co2')) {
            final co2Reading = SensorReading(
              timestamp: malaysiaTimestamp,
              value: (values['co2'] as num).toDouble(),
              type: SensorType.co2,
            );
            addReading(co2Reading, generateNotifications: false);
          }
          if (values.containsKey('temperature')) {
            final tempReading = SensorReading(
              timestamp: malaysiaTimestamp,
              value: (values['temperature'] as num).toDouble(),
              type: SensorType.temperature,
            );
            addReading(tempReading, generateNotifications: false);
          }
          if (values.containsKey('humidity')) {
            final humidityReading = SensorReading(
              timestamp: malaysiaTimestamp,
              value: (values['humidity'] as num).toDouble(),
              type: SensorType.humidity,
            );
            addReading(humidityReading, generateNotifications: false);
          }
        } catch (e) {
          continue;
        }
      }
    } catch (e) {
      // Error loading more data
    }
  }

  Future<void> fetchDataFromRealtimeDatabase() async {
    final database = FirebaseDatabase.instance.ref();
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');
    try {
      // Reduce initial load from 100 to 20 records for faster startup
      final snapshot =
          await database
              .child('sensor_data')
              .orderByKey()
              .limitToLast(20) // Reduced from 100 to 20
              .get();
      if (!snapshot.exists) {
        return;
      }
      final data = snapshot.value as Map<dynamic, dynamic>;
      final sortedEntries =
          data.entries.toList()..sort((a, b) => a.key.compareTo(b.key));

      // Process data in batches to avoid blocking UI
      for (var i = 0; i < sortedEntries.length; i++) {
        final entry = sortedEntries[i];
        final timestampStr = entry.key as String;
        final values = entry.value as Map<dynamic, dynamic>;
        try {
          final year = int.parse(timestampStr.substring(0, 4));
          final month = int.parse(timestampStr.substring(4, 6));
          final day = int.parse(timestampStr.substring(6, 8));
          final hour = int.parse(timestampStr.substring(8, 10));
          final minute = int.parse(timestampStr.substring(10, 12));
          final second = int.parse(timestampStr.substring(12, 14));
          final utcTimestamp = DateTime.utc(
            year,
            month,
            day,
            hour,
            minute,
            second,
          );
          final malaysiaTimestamp = tz.TZDateTime.from(
            utcTimestamp,
            malaysiaTimeZone,
          );
          if (values.containsKey('co2')) {
            final co2Reading = SensorReading(
              timestamp: malaysiaTimestamp,
              value: (values['co2'] as num).toDouble(),
              type: SensorType.co2,
            );
            addReading(co2Reading, generateNotifications: false);
          }
          if (values.containsKey('temperature')) {
            final tempReading = SensorReading(
              timestamp: malaysiaTimestamp,
              value: (values['temperature'] as num).toDouble(),
              type: SensorType.temperature,
            );
            addReading(tempReading, generateNotifications: false);
          }
          if (values.containsKey('humidity')) {
            final humidityReading = SensorReading(
              timestamp: malaysiaTimestamp,
              value: (values['humidity'] as num).toDouble(),
              type: SensorType.humidity,
            );
            addReading(humidityReading, generateNotifications: false);
          }

          // Allow UI to update every 5 records
          if (i % 5 == 0) {
            await Future.delayed(Duration.zero);
          }
        } catch (e) {
          continue;
        }
      }
    } catch (e) {
      // Error fetching data from Realtime Database
    }

    // Update last update time after fetching data
    _lastUpdateTime = currentMalaysiaTime;

    // Ensure current readings are set to the most recent after loading data
    validateCurrentReadings();

    // Validate and log timestamp synchronization
    validateAndSyncTimestamps();

    // Ensure data consistency
    ensureDataConsistency();

    // Log current readings after data load
    debugPrint('📊 Data loading completed:');
    debugPrint('Current CO2: ${_currentCo2?.value ?? "null"} ppm');
    debugPrint(
      'Current Temperature: ${_currentTemperature?.value ?? "null"}°C',
    );
    debugPrint('Current Humidity: ${_currentHumidity?.value ?? "null"}%');
    debugPrint(
      'Total readings loaded: CO2=${_readings[SensorType.co2]?.length ?? 0}, Temp=${_readings[SensorType.temperature]?.length ?? 0}, Humidity=${_readings[SensorType.humidity]?.length ?? 0}',
    );
  }

  // Start real-time streaming
  void startRealTimeStream() {
    if (_isStreaming) return;

    _isStreaming = true;
    final database = FirebaseDatabase.instance.ref();
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');

    _dataStreamSubscription = database
        .child('sensor_data')
        .onValue
        .listen(
          (DatabaseEvent event) {
            if (event.snapshot.exists) {
              final data = event.snapshot.value as Map<dynamic, dynamic>;

              // Process only the latest entry for real-time updates
              if (data.isNotEmpty) {
                final latestEntry = data.entries.last;
                final timestampStr = latestEntry.key as String;
                final values = latestEntry.value as Map<dynamic, dynamic>;

                try {
                  final year = int.parse(timestampStr.substring(0, 4));
                  final month = int.parse(timestampStr.substring(4, 6));
                  final day = int.parse(timestampStr.substring(6, 8));
                  final hour = int.parse(timestampStr.substring(8, 10));
                  final minute = int.parse(timestampStr.substring(10, 12));
                  final second = int.parse(timestampStr.substring(12, 14));
                  final utcTimestamp = DateTime.utc(
                    year,
                    month,
                    day,
                    hour,
                    minute,
                    second,
                  );
                  final malaysiaTimestamp = tz.TZDateTime.from(
                    utcTimestamp,
                    malaysiaTimeZone,
                  );

                  // Add new readings for each sensor type
                  if (values.containsKey('co2')) {
                    final co2Reading = SensorReading(
                      timestamp: malaysiaTimestamp,
                      value: (values['co2'] as num).toDouble(),
                      type: SensorType.co2,
                    );
                    addReading(co2Reading, generateNotifications: true);
                  }
                  if (values.containsKey('temperature')) {
                    final tempReading = SensorReading(
                      timestamp: malaysiaTimestamp,
                      value: (values['temperature'] as num).toDouble(),
                      type: SensorType.temperature,
                    );
                    addReading(tempReading, generateNotifications: true);
                  }
                  if (values.containsKey('humidity')) {
                    final humidityReading = SensorReading(
                      timestamp: malaysiaTimestamp,
                      value: (values['humidity'] as num).toDouble(),
                      type: SensorType.humidity,
                    );
                    addReading(humidityReading, generateNotifications: true);
                  }
                } catch (e) {
                  // Handle parsing errors silently
                }
              }
            }
          },
          onError: (error) {
            // Handle stream errors
            _isStreaming = false;
          },
        );
  }

  // Stop real-time streaming
  void stopRealTimeStream() {
    _dataStreamSubscription?.cancel();
    _dataStreamSubscription = null;
    _isStreaming = false;
  }

  // Dispose resources
  void dispose() {
    stopRealTimeStream();
  }

  /// Fetch sensor readings for a specific date from Firebase
  Future<List<SensorReading>> fetchReadingsForDate(DateTime date) async {
    try {
      final database = FirebaseDatabase.instance.ref();
      final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');
      final datePrefix = DateFormat(
        'yyyyMMdd',
      ).format(date); // e.g., '20240607'

      debugPrint('Fetching data for date: ${date.toString()}');
      debugPrint('Date prefix: $datePrefix');

      // Get all data and filter locally for better reliability
      final snapshot = await database.child('sensor_data').get();

      if (!snapshot.exists) {
        debugPrint('No data exists in sensor_data');
        return [];
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final List<SensorReading> readings = [];

      debugPrint('Total entries in database: ${data.length}');

      data.forEach((timestampStr, values) {
        try {
          final timestampString = timestampStr.toString();

          // Check if this timestamp belongs to our target date
          if (!timestampString.startsWith(datePrefix)) {
            return;
          }

          debugPrint('Processing timestamp: $timestampString');

          // Parse the timestamp
          if (timestampString.length < 14) {
            debugPrint('Invalid timestamp length: ${timestampString.length}');
            return;
          }

          final year = int.parse(timestampString.substring(0, 4));
          final month = int.parse(timestampString.substring(4, 6));
          final day = int.parse(timestampString.substring(6, 8));
          final hour = int.parse(timestampString.substring(8, 10));
          final minute = int.parse(timestampString.substring(10, 12));
          final second = int.parse(timestampString.substring(12, 14));

          final utcTimestamp = DateTime.utc(
            year,
            month,
            day,
            hour,
            minute,
            second,
          );
          final malaysiaTimestamp = tz.TZDateTime.from(
            utcTimestamp,
            malaysiaTimeZone,
          );

          final valueMap = values as Map<dynamic, dynamic>;

          // Add readings for each sensor type
          if (valueMap.containsKey('co2')) {
            readings.add(
              SensorReading(
                timestamp: malaysiaTimestamp,
                value: (valueMap['co2'] as num).toDouble(),
                type: SensorType.co2,
              ),
            );
          }
          if (valueMap.containsKey('temperature')) {
            readings.add(
              SensorReading(
                timestamp: malaysiaTimestamp,
                value: (valueMap['temperature'] as num).toDouble(),
                type: SensorType.temperature,
              ),
            );
          }
          if (valueMap.containsKey('humidity')) {
            readings.add(
              SensorReading(
                timestamp: malaysiaTimestamp,
                value: (valueMap['humidity'] as num).toDouble(),
                type: SensorType.humidity,
              ),
            );
          }
        } catch (e) {
          debugPrint('Error processing timestamp $timestampStr: $e');
        }
      });

      debugPrint('Found ${readings.length} readings for date $datePrefix');
      return readings;
    } catch (e) {
      debugPrint('Error in fetchReadingsForDate: $e');
      return [];
    }
  }

  // Test method to manually trigger notifications
  void testNotifications() {
    debugPrint('=== TESTING NOTIFICATIONS FOR ALL SENSOR TYPES ===');

    // Test CO2 notifications
    debugPrint('Testing CO2 notifications...');

    // Test critical CO2 notification
    final criticalCo2 = SensorReading(
      timestamp: DateTime.now(),
      value: 1500.0, // Critical level
      type: SensorType.co2,
    );
    addReading(criticalCo2, generateNotifications: true);
    debugPrint('✅ Critical CO2 notification triggered (1500 ppm)');

    // Test danger CO2 notification
    final dangerCo2 = SensorReading(
      timestamp: DateTime.now(),
      value: 1100.0, // Danger level
      type: SensorType.co2,
    );
    addReading(dangerCo2, generateNotifications: true);
    debugPrint('✅ Danger CO2 notification triggered (1100 ppm)');

    // Test warning CO2 notification
    final warningCo2 = SensorReading(
      timestamp: DateTime.now(),
      value: 900.0, // Warning level
      type: SensorType.co2,
    );
    addReading(warningCo2, generateNotifications: true);
    debugPrint('✅ Warning CO2 notification triggered (900 ppm)');

    // Test temperature notifications
    debugPrint('Testing temperature notifications...');

    // Test critical high temperature notification
    final criticalHighTemp = SensorReading(
      timestamp: DateTime.now(),
      value: 40.0, // Critical high level
      type: SensorType.temperature,
    );
    addReading(criticalHighTemp, generateNotifications: true);
    debugPrint('✅ Critical high temperature notification triggered (40°C)');

    // Test critical low temperature notification
    final criticalLowTemp = SensorReading(
      timestamp: DateTime.now(),
      value: 10.0, // Critical low level
      type: SensorType.temperature,
    );
    addReading(criticalLowTemp, generateNotifications: true);
    debugPrint('✅ Critical low temperature notification triggered (10°C)');

    // Test danger high temperature notification
    final dangerHighTemp = SensorReading(
      timestamp: DateTime.now(),
      value: 30.0, // Danger high level
      type: SensorType.temperature,
    );
    addReading(dangerHighTemp, generateNotifications: true);
    debugPrint('✅ Danger high temperature notification triggered (30°C)');

    // Test humidity notifications
    debugPrint('Testing humidity notifications...');

    // Test critical low humidity notification
    final criticalLowHumidity = SensorReading(
      timestamp: DateTime.now(),
      value: 30.0, // Critical low level
      type: SensorType.humidity,
    );
    addReading(criticalLowHumidity, generateNotifications: true);
    debugPrint('✅ Critical low humidity notification triggered (30%)');

    // Test critical high humidity notification
    final criticalHighHumidity = SensorReading(
      timestamp: DateTime.now(),
      value: 95.0, // Critical high level
      type: SensorType.humidity,
    );
    addReading(criticalHighHumidity, generateNotifications: true);
    debugPrint('✅ Critical high humidity notification triggered (95%)');

    // Test danger low humidity notification
    final dangerLowHumidity = SensorReading(
      timestamp: DateTime.now(),
      value: 55.0, // Danger low level
      type: SensorType.humidity,
    );
    addReading(dangerLowHumidity, generateNotifications: true);
    debugPrint('✅ Danger low humidity notification triggered (55%)');

    // Test danger high humidity notification
    final dangerHighHumidity = SensorReading(
      timestamp: DateTime.now(),
      value: 85.0, // Danger high level
      type: SensorType.humidity,
    );
    addReading(dangerHighHumidity, generateNotifications: true);
    debugPrint('✅ Danger high humidity notification triggered (85%)');

    debugPrint('=== NOTIFICATION TEST COMPLETED ===');
    debugPrint('Check for:');
    debugPrint('- Local push notifications');
    debugPrint('- In-app notification popups');
    debugPrint('- Telegram messages (if configured)');
    debugPrint('- Console logs for notification details');
  }

  // Test method to debug calendar functionality
  Future<void> testCalendarFunctionality() async {
    debugPrint('=== Testing Calendar Functionality ===');

    // Test today's date
    final today = DateTime.now();
    debugPrint('Testing today: ${today.toString()}');
    final todayReadings = await fetchReadingsForDate(today);
    debugPrint('Today readings: ${todayReadings.length}');

    // Test yesterday's date
    final yesterday = today.subtract(const Duration(days: 1));
    debugPrint('Testing yesterday: ${yesterday.toString()}');
    final yesterdayReadings = await fetchReadingsForDate(yesterday);
    debugPrint('Yesterday readings: ${yesterdayReadings.length}');

    // Test a week ago
    final weekAgo = today.subtract(const Duration(days: 7));
    debugPrint('Testing week ago: ${weekAgo.toString()}');
    final weekAgoReadings = await fetchReadingsForDate(weekAgo);
    debugPrint('Week ago readings: ${weekAgoReadings.length}');

    debugPrint('=== Calendar Test Complete ===');
  }

  /// Request manual sensor reading from microcontroller
  Future<void> requestManualReading() async {
    try {
      debugPrint('=== REQUESTING MANUAL SENSOR READING ===');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');

      final database = FirebaseDatabase.instance.ref();
      final refreshRef = database.child('refresh_requests');

      // Validate Firebase connection first
      debugPrint('Testing Firebase connection...');
      try {
        await database.child('sensor_data').limitToLast(1).get();
        debugPrint('✅ Firebase connection: OK');
      } catch (e) {
        debugPrint('❌ Firebase connection failed: $e');
        throw Exception('Firebase connection failed: $e');
      }

      // Check if there are any pending requests that might be causing conflicts
      try {
        final pendingSnapshot =
            await refreshRef.orderByChild('status').equalTo('pending').get();
        if (pendingSnapshot.exists) {
          final pendingData = pendingSnapshot.value as Map<dynamic, dynamic>;
          final pendingCount = pendingData.length;
          debugPrint('⚠️ Found $pendingCount pending refresh requests');

          if (pendingCount > 3) {
            debugPrint('⚠️ Too many pending requests - clearing old ones');
            // Clear old pending requests to prevent overload
            for (var entry in pendingData.entries) {
              final requestTime = DateTime.parse(entry.value['timestamp']);
              final age = DateTime.now().difference(requestTime);
              if (age.inMinutes > 5) {
                // Clear requests older than 5 minutes
                await refreshRef.child(entry.key).remove();
                debugPrint('🗑️ Cleared old request: ${entry.key}');
              }
            }
          }
        }
      } catch (e) {
        debugPrint('⚠️ Error checking pending requests: $e');
      }

      // Create a new refresh request with minimal data to reduce SSL load
      debugPrint('Creating refresh request...');
      final newRequestRef = refreshRef.push();
      final requestId = newRequestRef.key!;
      final timestamp = DateTime.now().toIso8601String();

      // Simplified request data to reduce SSL payload
      final requestData = {
        'id': requestId,
        't': timestamp, // Shortened key
        's': 'pending', // Shortened key
        'v': '1.0', // Shortened key
      };

      debugPrint('Request data: $requestData');

      // Write with retry logic
      bool writeSuccess = false;
      int retryCount = 0;
      const maxRetries = 3;

      while (!writeSuccess && retryCount < maxRetries) {
        try {
          await newRequestRef.set(requestData);
          writeSuccess = true;
          debugPrint(
            '✅ Refresh request written to Firebase (attempt ${retryCount + 1})',
          );
        } catch (e) {
          retryCount++;
          debugPrint('❌ Write attempt $retryCount failed: $e');
          if (retryCount < maxRetries) {
            await Future.delayed(
              Duration(seconds: retryCount),
            ); // Exponential backoff
          }
        }
      }

      if (!writeSuccess) {
        throw Exception(
          'Failed to write refresh request after $maxRetries attempts',
        );
      }

      debugPrint('Request ID: $requestId');
      debugPrint('Firebase path: refresh_requests/$requestId');

      // Simple verification without additional Firebase reads
      debugPrint('✅ Request created successfully');
      debugPrint(
        '📱 Microcontroller should detect this request within 30 seconds',
      );
      debugPrint('📊 Check Firebase console at: refresh_requests/$requestId');

      // Add a note about potential SSL issues
      debugPrint('💡 Note: If ESP32 shows SSL errors, it may need:');
      debugPrint('   - More memory for SSL operations');
      debugPrint('   - Larger SSL buffer size');
      debugPrint('   - WiFi connection stability check');

      debugPrint('=== MANUAL READING REQUEST COMPLETED ===');
    } catch (e) {
      debugPrint('❌ ERROR REQUESTING MANUAL READING: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error details: ${e.toString()}');

      // Provide helpful error messages
      if (e.toString().contains('SSL') || e.toString().contains('connection')) {
        debugPrint('🔧 SSL/Connection Issue Detected:');
        debugPrint('   - Check ESP32 WiFi connection');
        debugPrint('   - Verify ESP32 has enough memory');
        debugPrint('   - Consider restarting ESP32');
        debugPrint('   - Check Firebase credentials');
      }

      rethrow; // Re-throw to allow UI to handle the error
    }
  }

  /// Test Firebase connection
  Future<void> testFirebaseConnection() async {
    try {
      debugPrint('Testing Firebase connection...');

      final database = FirebaseDatabase.instance.ref();

      // Test reading from sensor_data
      final sensorSnapshot =
          await database.child('sensor_data').limitToLast(1).get();
      debugPrint(
        'Sensor data read test: ${sensorSnapshot.exists ? 'SUCCESS' : 'NO DATA'}',
      );

      // Test writing to a test node
      final testRef = database.child('connection_test');
      await testRef.set({
        'timestamp': DateTime.now().toIso8601String(),
        'test': 'connection_test',
        'status': 'success',
      });
      debugPrint('Firebase write test: SUCCESS');

      // Clean up test data
      await testRef.remove();
      debugPrint('Firebase cleanup test: SUCCESS');

      debugPrint('✅ Firebase connection test: ALL TESTS PASSED');
    } catch (e) {
      debugPrint('❌ Firebase connection test failed: $e');
      debugPrint('Error details: ${e.toString()}');
    }
  }

  // Check current sensor values for notifications after login
  void checkCurrentValuesForNotifications() {
    debugPrint(
      '🔍 Checking current sensor values for notifications after login...',
    );

    // Debug current values
    debugPrint('Current CO2: ${_currentCo2?.value ?? "null"}');
    debugPrint('Current Temperature: ${_currentTemperature?.value ?? "null"}');
    debugPrint('Current Humidity: ${_currentHumidity?.value ?? "null"}');

    // Check CO2
    if (_currentCo2 != null) {
      debugPrint('🔍 Checking CO2: ${_currentCo2!.value} ppm');
      debugPrint(
        'CO2 notification severity: ${_currentCo2!.notificationSeverity}',
      );
      if (_currentCo2!.notificationSeverity != NotificationSeverity.none) {
        if (!_wasNotificationDeleted(_currentCo2!)) {
          _notifications.add(_currentCo2!);
          debugPrint(
            '✅ Added CO2 notification from current value: ${_currentCo2!.value}',
          );
        } else {
          debugPrint('🚫 CO2 notification was previously deleted');
        }
      } else {
        debugPrint('✅ CO2 value is normal: ${_currentCo2!.value} ppm');
      }
    } else {
      debugPrint('⚠️ No current CO2 reading available');
    }

    // Check Temperature
    if (_currentTemperature != null) {
      debugPrint('🔍 Checking Temperature: ${_currentTemperature!.value}°C');
      debugPrint(
        'Temperature notification severity: ${_currentTemperature!.notificationSeverity}',
      );
      if (_currentTemperature!.notificationSeverity !=
          NotificationSeverity.none) {
        if (!_wasNotificationDeleted(_currentTemperature!)) {
          _notifications.add(_currentTemperature!);
          debugPrint(
            '✅ Added Temperature notification from current value: ${_currentTemperature!.value}',
          );
        } else {
          debugPrint('🚫 Temperature notification was previously deleted');
        }
      } else {
        debugPrint(
          '✅ Temperature value is normal: ${_currentTemperature!.value}°C',
        );
      }
    } else {
      debugPrint('⚠️ No current Temperature reading available');
    }

    // Check Humidity
    if (_currentHumidity != null) {
      debugPrint('🔍 Checking Humidity: ${_currentHumidity!.value}%');
      debugPrint(
        'Humidity notification severity: ${_currentHumidity!.notificationSeverity}',
      );
      if (_currentHumidity!.notificationSeverity != NotificationSeverity.none) {
        if (!_wasNotificationDeleted(_currentHumidity!)) {
          _notifications.add(_currentHumidity!);
          debugPrint(
            '✅ Added Humidity notification from current value: ${_currentHumidity!.value}',
          );
        } else {
          debugPrint('🚫 Humidity notification was previously deleted');
        }
      } else {
        debugPrint('✅ Humidity value is normal: ${_currentHumidity!.value}%');
      }
    } else {
      debugPrint('⚠️ No current Humidity reading available');
    }

    // Update notification status
    if (_notifications.isNotEmpty) {
      _newNotification.value = true;
      debugPrint(
        '📱 Found ${_notifications.length} active notifications after login',
      );
      debugPrint(
        'Notifications: ${_notifications.map((n) => '${n.type.displayName}: ${n.value}').join(', ')}',
      );
    } else {
      debugPrint('✅ No active notifications found after login');
    }
  }

  // Clear notifications on app startup
  void clearNotificationsOnStartup() {
    _notifications.clear();
    _newNotification.value = false;
    debugPrint('🧹 Cleared notifications on app startup');
  }

  // Get current Malaysia time
  DateTime get currentMalaysiaTime {
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');
    return tz.TZDateTime.now(malaysiaTimeZone);
  }

  // Validate and synchronize sensor data timestamps
  void validateAndSyncTimestamps() {
    debugPrint('🕐 Validating and synchronizing timestamps...');

    // Check if current readings are within reasonable time range
    final now = currentMalaysiaTime;
    final maxAge = Duration(
      minutes: 30,
    ); // Consider data stale after 30 minutes

    if (_currentCo2 != null) {
      final age = now.difference(_currentCo2!.timestamp);
      if (age > maxAge) {
        debugPrint('⚠️ CO2 reading is ${age.inMinutes} minutes old');
      } else {
        debugPrint('✅ CO2 reading is ${age.inMinutes} minutes old');
      }
    }

    if (_currentTemperature != null) {
      final age = now.difference(_currentTemperature!.timestamp);
      if (age > maxAge) {
        debugPrint('⚠️ Temperature reading is ${age.inMinutes} minutes old');
      } else {
        debugPrint('✅ Temperature reading is ${age.inMinutes} minutes old');
      }
    }

    if (_currentHumidity != null) {
      final age = now.difference(_currentHumidity!.timestamp);
      if (age > maxAge) {
        debugPrint('⚠️ Humidity reading is ${age.inMinutes} minutes old');
      } else {
        debugPrint('✅ Humidity reading is ${age.inMinutes} minutes old');
      }
    }

    // Log last update time
    if (_lastUpdateTime != null) {
      final lastUpdateAge = now.difference(_lastUpdateTime!);
      debugPrint('📊 Last data update: ${lastUpdateAge.inMinutes} minutes ago');
    }
  }

  // Get formatted last update time for display
  String get formattedLastUpdateTime {
    if (_lastUpdateTime == null) {
      return 'No data available';
    }

    final now = currentMalaysiaTime;
    final difference = now.difference(_lastUpdateTime!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  // Get detailed last update time with exact timestamp
  String get detailedLastUpdateTime {
    if (_lastUpdateTime == null) {
      return 'No data available';
    }

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    return dateFormat.format(_lastUpdateTime!);
  }

  // Ensure data consistency between readings and history
  void ensureDataConsistency() {
    debugPrint('🔄 Ensuring data consistency...');

    // Sort all readings by timestamp to ensure chronological order
    for (var sensorType in SensorType.values) {
      final readings = _readings[sensorType];
      if (readings != null && readings.isNotEmpty) {
        readings.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        debugPrint(
          '📊 Sorted ${readings.length} ${sensorType.displayName} readings',
        );
      }
    }

    // Sort notifications by timestamp
    _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    debugPrint('📋 Sorted ${_notifications.length} notifications');

    // Validate current readings are the most recent
    validateCurrentReadings();

    debugPrint('✅ Data consistency check completed');
  }

  // Validate that current readings are the most recent
  void validateCurrentReadings() {
    // Check CO2
    final co2Readings = _readings[SensorType.co2];
    if (co2Readings != null && co2Readings.isNotEmpty) {
      final mostRecent = co2Readings.last;
      if (_currentCo2 != mostRecent) {
        debugPrint('🔄 Updating current CO2 reading to most recent');
        _currentCo2 = mostRecent;
      }
    }

    // Check Temperature
    final tempReadings = _readings[SensorType.temperature];
    if (tempReadings != null && tempReadings.isNotEmpty) {
      final mostRecent = tempReadings.last;
      if (_currentTemperature != mostRecent) {
        debugPrint('🔄 Updating current Temperature reading to most recent');
        _currentTemperature = mostRecent;
      }
    }

    // Check Humidity
    final humidityReadings = _readings[SensorType.humidity];
    if (humidityReadings != null && humidityReadings.isNotEmpty) {
      final mostRecent = humidityReadings.last;
      if (_currentHumidity != mostRecent) {
        debugPrint('🔄 Updating current Humidity reading to most recent');
        _currentHumidity = mostRecent;
      }
    }
  }

  /// Get synchronized sensor readings for a specific date with proper timezone handling
  Future<List<SensorReading>> getSynchronizedReadingsForDate(
    DateTime date,
  ) async {
    debugPrint('🕐 Getting synchronized readings for date: ${date.toString()}');

    try {
      final database = FirebaseDatabase.instance.ref();
      final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');

      // Convert input date to Malaysia timezone
      final malaysiaDate = tz.TZDateTime.from(date, malaysiaTimeZone);
      final datePrefix = DateFormat('yyyyMMdd').format(malaysiaDate);

      debugPrint('📅 Date prefix for query: $datePrefix');
      debugPrint('🌏 Malaysia timezone: ${malaysiaTimeZone.name}');

      // Get all data and filter locally for better reliability
      final snapshot = await database.child('sensor_data').get();

      if (!snapshot.exists) {
        debugPrint('❌ No data exists in sensor_data');
        return [];
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final List<SensorReading> readings = [];

      debugPrint('📊 Total entries in database: ${data.length}');

      data.forEach((timestampStr, values) {
        try {
          final timestampString = timestampStr.toString();

          // Check if this timestamp belongs to our target date
          if (!timestampString.startsWith(datePrefix)) {
            return;
          }

          // Parse the timestamp with proper timezone conversion
          if (timestampString.length < 14) {
            debugPrint(
              '⚠️ Invalid timestamp length: ${timestampString.length}',
            );
            return;
          }

          final year = int.parse(timestampString.substring(0, 4));
          final month = int.parse(timestampString.substring(4, 6));
          final day = int.parse(timestampString.substring(6, 8));
          final hour = int.parse(timestampString.substring(8, 10));
          final minute = int.parse(timestampString.substring(10, 12));
          final second = int.parse(timestampString.substring(12, 14));

          final utcTimestamp = DateTime.utc(
            year,
            month,
            day,
            hour,
            minute,
            second,
          );
          final malaysiaTimestamp = tz.TZDateTime.from(
            utcTimestamp,
            malaysiaTimeZone,
          );

          final valueMap = values as Map<dynamic, dynamic>;

          // Add readings for each sensor type with synchronized timestamps
          if (valueMap.containsKey('co2')) {
            readings.add(
              SensorReading(
                timestamp: malaysiaTimestamp,
                value: (valueMap['co2'] as num).toDouble(),
                type: SensorType.co2,
              ),
            );
          }
          if (valueMap.containsKey('temperature')) {
            readings.add(
              SensorReading(
                timestamp: malaysiaTimestamp,
                value: (valueMap['temperature'] as num).toDouble(),
                type: SensorType.temperature,
              ),
            );
          }
          if (valueMap.containsKey('humidity')) {
            readings.add(
              SensorReading(
                timestamp: malaysiaTimestamp,
                value: (valueMap['humidity'] as num).toDouble(),
                type: SensorType.humidity,
              ),
            );
          }
        } catch (e) {
          debugPrint('❌ Error processing timestamp $timestampStr: $e');
        }
      });

      // Sort readings by timestamp to ensure chronological order
      readings.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      debugPrint(
        '✅ Retrieved ${readings.length} synchronized readings for $datePrefix',
      );

      // Log time range of retrieved data
      if (readings.isNotEmpty) {
        final firstReading = readings.first;
        final lastReading = readings.last;
        debugPrint(
          '📊 Time range: ${firstReading.timestamp} to ${lastReading.timestamp}',
        );
      }

      return readings;
    } catch (e) {
      debugPrint('❌ Error getting synchronized readings: $e');
      return [];
    }
  }

  // Force check all sensor values for notifications (for debugging)
  void forceCheckAllSensorValues() {
    debugPrint('🔧 FORCE CHECKING ALL SENSOR VALUES FOR NOTIFICATIONS');

    // Ensure current readings are set to the most recent
    validateCurrentReadings();

    // Clear any existing notifications first
    _notifications.clear();
    _newNotification.value = false;

    // Check each sensor type
    debugPrint('=== CHECKING CO2 ===');
    final co2Readings = _readings[SensorType.co2];
    if (co2Readings != null && co2Readings.isNotEmpty) {
      final mostRecentCo2 = co2Readings.last;
      debugPrint(
        'Most recent CO2: ${mostRecentCo2.value} ppm at ${mostRecentCo2.timestamp}',
      );
      debugPrint('CO2 severity: ${mostRecentCo2.notificationSeverity}');

      if (mostRecentCo2.notificationSeverity != NotificationSeverity.none) {
        _notifications.add(mostRecentCo2);
        debugPrint('✅ Added CO2 notification');
      }
    } else {
      debugPrint('⚠️ No CO2 readings available');
    }

    debugPrint('=== CHECKING TEMPERATURE ===');
    final tempReadings = _readings[SensorType.temperature];
    if (tempReadings != null && tempReadings.isNotEmpty) {
      final mostRecentTemp = tempReadings.last;
      debugPrint(
        'Most recent Temperature: ${mostRecentTemp.value}°C at ${mostRecentTemp.timestamp}',
      );
      debugPrint(
        'Temperature severity: ${mostRecentTemp.notificationSeverity}',
      );

      if (mostRecentTemp.notificationSeverity != NotificationSeverity.none) {
        _notifications.add(mostRecentTemp);
        debugPrint('✅ Added Temperature notification');
      }
    } else {
      debugPrint('⚠️ No Temperature readings available');
    }

    debugPrint('=== CHECKING HUMIDITY ===');
    final humidityReadings = _readings[SensorType.humidity];
    if (humidityReadings != null && humidityReadings.isNotEmpty) {
      final mostRecentHumidity = humidityReadings.last;
      debugPrint(
        'Most recent Humidity: ${mostRecentHumidity.value}% at ${mostRecentHumidity.timestamp}',
      );
      debugPrint(
        'Humidity severity: ${mostRecentHumidity.notificationSeverity}',
      );

      if (mostRecentHumidity.notificationSeverity !=
          NotificationSeverity.none) {
        _notifications.add(mostRecentHumidity);
        debugPrint('✅ Added Humidity notification');
      }
    } else {
      debugPrint('⚠️ No Humidity readings available');
    }

    // Update notification status
    if (_notifications.isNotEmpty) {
      _newNotification.value = true;
      debugPrint('📱 Found ${_notifications.length} active notifications');
      debugPrint(
        'Notifications: ${_notifications.map((n) => '${n.type.displayName}: ${n.value}').join(', ')}',
      );
    } else {
      debugPrint('✅ No active notifications found');
    }

    debugPrint('🔧 FORCE CHECK COMPLETED');
  }

  /// Check the status of refresh requests
  Future<Map<String, dynamic>> checkRefreshRequestStatus() async {
    try {
      debugPrint('🔍 Checking refresh request status...');

      final database = FirebaseDatabase.instance.ref();
      final refreshRef = database.child('refresh_requests');

      final snapshot = await refreshRef.orderByChild('t').limitToLast(10).get();

      if (!snapshot.exists) {
        return {
          'status': 'no_requests',
          'message': 'No refresh requests found',
          'count': 0,
        };
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final requests = <Map<String, dynamic>>[];

      data.forEach((key, value) {
        final request = value as Map<dynamic, dynamic>;
        requests.add({
          'id': key,
          'timestamp': request['t'] ?? request['timestamp'] ?? 'unknown',
          'status': request['s'] ?? request['status'] ?? 'unknown',
          'age_minutes': _calculateAge(request['t'] ?? request['timestamp']),
        });
      });

      // Sort by timestamp (newest first)
      requests.sort(
        (a, b) =>
            (b['timestamp'] as String).compareTo(a['timestamp'] as String),
      );

      final pendingCount =
          requests.where((r) => r['status'] == 'pending').length;
      final completedCount =
          requests.where((r) => r['status'] == 'completed').length;
      final failedCount = requests.where((r) => r['status'] == 'failed').length;

      return {
        'status': 'success',
        'total_requests': requests.length,
        'pending': pendingCount,
        'completed': completedCount,
        'failed': failedCount,
        'recent_requests': requests.take(5).toList(),
        'message': 'Found ${requests.length} refresh requests',
      };
    } catch (e) {
      debugPrint('❌ Error checking refresh request status: $e');
      return {
        'status': 'error',
        'message': 'Failed to check refresh requests: $e',
        'count': 0,
      };
    }
  }

  /// Calculate age of a timestamp in minutes
  int _calculateAge(String? timestamp) {
    if (timestamp == null) return -1;
    try {
      final requestTime = DateTime.parse(timestamp);
      final age = DateTime.now().difference(requestTime);
      return age.inMinutes;
    } catch (e) {
      return -1;
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final _repo = SensorDataRepository();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SensorDataRepository>.value(value: _repo),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'SMARTDash',
            theme: themeProvider.theme,
            home: FutureBuilder<bool>(
              future: _checkAutoLogin(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Scaffold(
                    body: Container(
                      decoration: BoxDecoration(
                        gradient: themeProvider.getBackgroundGradient(),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 24),
                            Text(
                              'Loading SMARTDash...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                // If user is logged in or has valid saved credentials, go to main screen
                if (snapshot.data == true) {
                  return const MainScreen();
                }

                // Otherwise, show login page
                return const LoginPage();
              },
            ),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  Future<bool> _checkAutoLogin() async {
    // Check if user should auto-login
    final shouldAutoLogin = await UserService.shouldAutoLogin();
    if (!shouldAutoLogin) {
      return false;
    }

    // If user is already logged in, return true
    final isLoggedIn = await UserService.isUserLoggedIn();
    if (isLoggedIn) {
      return true;
    }

    // Auto-login with saved credentials
    final credentials = await UserService.getSavedCredentials();
    final input = credentials['email'] ?? '';

    if (input.isNotEmpty) {
      String name = 'User';
      String role = 'user';
      String email = input;

      // Fetch user info from Firebase by email or username
      final usersRef = FirebaseDatabase.instance.ref().child('users');
      final snapshot = await usersRef.get();
      if (snapshot.exists) {
        final Map<dynamic, dynamic> data =
            snapshot.value as Map<dynamic, dynamic>;
        for (final entry in data.entries) {
          final userData = Map<String, dynamic>.from(entry.value);
          final userEmail = userData['email']?.toString().toLowerCase() ?? '';
          final userName = userData['name']?.toString().toLowerCase() ?? '';
          if (userEmail == input.toLowerCase() ||
              userName == input.toLowerCase()) {
            email = userData['email']?.toString() ?? email;
            role = userData['role']?.toString() ?? 'user';
            name = userData['name']?.toString() ?? name;
            break;
          }
        }
      }

      await UserService.setCurrentUser(email: email, name: name, role: role);
      return true;
    }

    return false;
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  final SensorDataRepository _repo = SensorDataRepository();
  late List<Widget> _pages;
  late Future<void> _fetchDataFuture;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Start data fetching immediately
    _fetchDataFuture = _repo.fetchDataFromRealtimeDatabase();

    // Initialize pages lazily to reduce startup time
    _pages = [
      HomePage(onRefresh: _refreshData),
      Co2Page(onRefresh: _refreshData),
      TemperaturePage(onRefresh: _refreshData),
      HumidityPage(onRefresh: _refreshData),
    ];

    _repo.newNotification.addListener(_showNotificationPopup);
    _repo.dataUpdateTrigger.addListener(_onDataUpdate);
    _animationController.forward();

    // Defer real-time streaming to after initial load and UI is ready
    _fetchDataFuture.then((_) {
      // Ensure current readings are properly set
      _repo.validateCurrentReadings();

      // Check current sensor values for notifications after login
      _repo.checkCurrentValuesForNotifications();

      // Add a small delay to ensure UI is fully rendered
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _repo.startRealTimeStream();
        }
      });
    });

    // Clear notifications on app startup
    _repo.clearNotificationsOnStartup();
  }

  void _showNotificationPopup() {
    if (_repo.newNotification.value && _repo.notifications.isNotEmpty) {
      final latestNotification = _repo.notifications.last;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return NotificationPopup(
            reading: latestNotification,
            onDismiss: () {
              Navigator.of(context).pop();
              _repo.newNotification.value = false; // Reset notification trigger
            },
          );
        },
      );
    }
  }

  void _onDataUpdate() {
    // Trigger UI rebuild when new data arrives
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _fetchDataFuture = _repo.fetchDataFromRealtimeDatabase();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _animationController.reset();
    _animationController.forward();
  }

  Color getIconColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFF1565C0); // Home
      case 1:
        return const Color(0xFF2196F3); // CO₂
      case 2:
        return const Color(0xFFE53935); // Temperature
      case 3:
        return const Color(0xFF4CAF50); // Humidity
      default:
        return const Color(0xFF1565C0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _repo.newNotification.removeListener(_showNotificationPopup);
    _repo.dataUpdateTrigger.removeListener(_onDataUpdate);
    _repo.dispose(); // Clean up real-time stream
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return FutureBuilder(
      future: _fetchDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildSkeletonScreen(themeProvider);
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFE53935), Color(0xFFEF5350)],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.white,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        } else {
          return Scaffold(
            key: _scaffoldKey,
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      'assets/app_icon.png',
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('SMARTDash'),
                ],
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: themeProvider.getAppBarGradient(),
                ),
              ),
            ),
            body: Container(
              decoration: BoxDecoration(
                gradient: themeProvider.getBackgroundGradient(),
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: _pages[_selectedIndex],
              ),
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
                child: BottomNavigationBar(
                  backgroundColor:
                      themeProvider.isDarkMode
                          ? const Color(0xFF1E1E1E)
                          : Colors.white,
                  selectedItemColor: getIconColor(_selectedIndex),
                  unselectedItemColor:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[400],
                  selectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                  type: BottomNavigationBarType.fixed,
                  elevation: 0,
                  items: [
                    BottomNavigationBarItem(
                      icon: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.all(_selectedIndex == 0 ? 8 : 4),
                        decoration: BoxDecoration(
                          color:
                              _selectedIndex == 0
                                  ? getIconColor(0).withValues(alpha: 0.1)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.home),
                      ),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.all(_selectedIndex == 1 ? 8 : 4),
                        decoration: BoxDecoration(
                          color:
                              _selectedIndex == 1
                                  ? getIconColor(1).withValues(alpha: 0.1)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.air),
                      ),
                      label: 'CO₂',
                    ),
                    BottomNavigationBarItem(
                      icon: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.all(_selectedIndex == 2 ? 8 : 4),
                        decoration: BoxDecoration(
                          color:
                              _selectedIndex == 2
                                  ? getIconColor(2).withValues(alpha: 0.1)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.thermostat),
                      ),
                      label: 'Temperature',
                    ),
                    BottomNavigationBarItem(
                      icon: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.all(_selectedIndex == 3 ? 8 : 4),
                        decoration: BoxDecoration(
                          color:
                              _selectedIndex == 3
                                  ? getIconColor(3).withValues(alpha: 0.1)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.water_drop),
                      ),
                      label: 'Humidity',
                    ),
                  ],
                  currentIndex: _selectedIndex,
                  onTap: _onItemTapped,
                ),
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildSkeletonScreen(ThemeProvider themeProvider) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.getBackgroundGradient(),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Bar Skeleton
                _buildSkeletonAppBar(themeProvider),
                const SizedBox(height: 24),

                // Sensor Cards Skeleton
                _buildSkeletonSensorCards(themeProvider),
                const SizedBox(height: 24),

                // Info Board Skeleton
                _buildSkeletonInfoBoard(themeProvider),
                const SizedBox(height: 24),

                // System Status Skeleton
                _buildSkeletonSystemStatus(themeProvider),
                const SizedBox(height: 24),

                // Recent History Skeleton
                _buildSkeletonRecentHistory(themeProvider),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildSkeletonBottomNav(themeProvider),
    );
  }

  Widget _buildSkeletonAppBar(ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: themeProvider.getAppBarGradient(),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildSkeletonCircle(24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSkeletonText(120, 20),
                const SizedBox(height: 4),
                _buildSkeletonText(80, 14),
              ],
            ),
          ),
          _buildSkeletonCircle(40),
        ],
      ),
    );
  }

  Widget _buildSkeletonSensorCards(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonText(100, 18),
        const SizedBox(height: 16),
        Column(
          children: List.generate(
            3,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildSkeletonSensorCard(themeProvider),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonSensorCard(ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildSkeletonCircle(48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSkeletonText(80, 16),
                const SizedBox(height: 8),
                _buildSkeletonText(60, 24),
                const SizedBox(height: 4),
                _buildSkeletonText(100, 12),
              ],
            ),
          ),
          _buildSkeletonCircle(32),
        ],
      ),
    );
  }

  Widget _buildSkeletonInfoBoard(ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildSkeletonCircle(24),
              const SizedBox(width: 12),
              _buildSkeletonText(120, 18),
            ],
          ),
          const SizedBox(height: 16),
          _buildSkeletonText(200, 14),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              2,
              (index) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 0 ? 8 : 0),
                  child: _buildSkeletonConditionItem(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              2,
              (index) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 0 ? 8 : 0),
                  child: _buildSkeletonConditionItem(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonConditionItem() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildSkeletonCircle(16),
          const SizedBox(height: 8),
          _buildSkeletonText(40, 10),
          const SizedBox(height: 4),
          _buildSkeletonText(60, 12),
        ],
      ),
    );
  }

  Widget _buildSkeletonSystemStatus(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonText(100, 18),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color:
                themeProvider.isDarkMode
                    ? const Color(0xFF2D2D2D)
                    : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: List.generate(
              3,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: index < 2 ? 12 : 0),
                child: _buildSkeletonNotificationItem(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonNotificationItem() {
    return Row(
      children: [
        _buildSkeletonCircle(16),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSkeletonText(150, 14),
              const SizedBox(height: 4),
              _buildSkeletonText(100, 12),
            ],
          ),
        ),
        _buildSkeletonCircle(20),
      ],
    );
  }

  Widget _buildSkeletonRecentHistory(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonText(100, 18),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color:
                themeProvider.isDarkMode
                    ? const Color(0xFF2D2D2D)
                    : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: List.generate(
              5,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: index < 4 ? 12 : 0),
                child: _buildSkeletonHistoryItem(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonHistoryItem() {
    return Row(
      children: [
        _buildSkeletonCircle(12),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSkeletonText(120, 14),
              const SizedBox(height: 2),
              _buildSkeletonText(80, 12),
            ],
          ),
        ),
        _buildSkeletonText(60, 14),
      ],
    );
  }

  Widget _buildSkeletonBottomNav(ThemeProvider themeProvider) {
    return Container(
      decoration: BoxDecoration(
        color:
            themeProvider.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(4, (index) => _buildSkeletonNavItem()),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonNavItem() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSkeletonCircle(24),
        const SizedBox(height: 4),
        _buildSkeletonText(30, 10),
      ],
    );
  }

  Widget _buildSkeletonText(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  Widget _buildSkeletonCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.3),
        shape: BoxShape.circle,
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebasePerformance performance = FirebasePerformance.instance;
  await performance.setPerformanceCollectionEnabled(
    true,
  ); // Explicitly enable performance collection
  await initializeDateFormatting('ms_MY', null);
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));

  // Initialize notification service
  await NotificationService().initialize();

  // Initialize background service
  await BackgroundService.initialize();

  // Initialize demo users
  await DemoUserInitializer.initializeDemoUsers();

  // Call this function to test manual network monitoring and ensure a trace is sent
  await makeMonitoredRequest();

  runApp(MyApp());
}

// Example function to manually instrument a network request for Firebase Performance Monitoring
dynamic makeMonitoredRequest() async {
  final metric = FirebasePerformance.instance.newHttpMetric(
    'https://jsonplaceholder.typicode.com/todos/1',
    HttpMethod.Get,
  );
  await metric.start();
  final response = await http.get(
    Uri.parse('https://jsonplaceholder.typicode.com/todos/1'),
  );
  metric
    ..responseContentType = response.headers['content-type']
    ..httpResponseCode = response.statusCode
    ..responsePayloadSize = response.body.length;
  await metric.stop();
}
