import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_database/firebase_database.dart';
import 'main.dart';
import 'theme_provider.dart';
import 'services/notification_service.dart';
import 'services/background_service.dart';
import 'services/email_service.dart';
import 'package:intl/intl.dart';
import 'telegram_notification_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _backgroundNotificationsEnabled = false;
  bool _co2AlertsEnabled = true;
  bool _temperatureAlertsEnabled = true;
  bool _humidityAlertsEnabled = true;
  bool _telegramNotificationsEnabled = true;
  String _selectedLanguage = 'English';
  String _selectedUnit = 'Metric';

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _backgroundNotificationsEnabled =
          prefs.getBool('background_notifications_enabled') ?? false;
      _co2AlertsEnabled = prefs.getBool('co2_alerts_enabled') ?? true;
      _temperatureAlertsEnabled =
          prefs.getBool('temperature_alerts_enabled') ?? true;
      _humidityAlertsEnabled = prefs.getBool('humidity_alerts_enabled') ?? true;
      _telegramNotificationsEnabled =
          prefs.getBool('telegram_notifications_enabled') ?? true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor:
            themeProvider.isDarkMode
                ? const Color(0xFF1E1E1E)
                : const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.getBackgroundGradient(),
        ),
        child: ListView(
          children: [
            _buildSection('Appearance', [
              SwitchListTile(
                title: Text(
                  'Dark Mode',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Enable dark theme',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: themeProvider.isDarkMode,
                onChanged: (bool value) {
                  themeProvider.setThemeMode(value);
                },
              ),
            ], themeProvider),
            _buildSection('Notifications', [
              SwitchListTile(
                title: Text(
                  'Enable Push Notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Receive alerts when app is closed',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: _notificationsEnabled,
                onChanged: (bool value) async {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                  await NotificationService().setNotificationsEnabled(value);
                },
              ),
              SwitchListTile(
                title: Text(
                  'Background Notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Receive alerts when app is closed',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: _backgroundNotificationsEnabled,
                onChanged: (bool value) async {
                  setState(() {
                    _backgroundNotificationsEnabled = value;
                  });
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool(
                    'background_notifications_enabled',
                    value,
                  );

                  // Enable/disable background service
                  await BackgroundService.setBackgroundTasksEnabled(value);
                },
              ),
              SwitchListTile(
                title: Text(
                  'CO₂ Alerts',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Alert when CO₂ > 1000 ppm',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: _co2AlertsEnabled,
                onChanged: (bool value) async {
                  setState(() {
                    _co2AlertsEnabled = value;
                  });
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('co2_alerts_enabled', value);
                },
              ),
              SwitchListTile(
                title: Text(
                  'Temperature Alerts',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Alert when temperature > 35°C',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: _temperatureAlertsEnabled,
                onChanged: (bool value) async {
                  setState(() {
                    _temperatureAlertsEnabled = value;
                  });
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('temperature_alerts_enabled', value);
                },
              ),
              SwitchListTile(
                title: Text(
                  'Humidity Alerts',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Alert when humidity < 60%',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: _humidityAlertsEnabled,
                onChanged: (bool value) async {
                  setState(() {
                    _humidityAlertsEnabled = value;
                  });
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('humidity_alerts_enabled', value);
                },
              ),
              SwitchListTile(
                title: Text(
                  'Telegram Notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Send alerts to Telegram bot',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                value: _telegramNotificationsEnabled,
                onChanged: (bool value) async {
                  setState(() {
                    _telegramNotificationsEnabled = value;
                  });
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('telegram_notifications_enabled', value);
                },
              ),
            ], themeProvider),
            _buildSection('Language', [
              ListTile(
                title: Text(
                  'Language',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  _selectedLanguage,
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  _showLanguageDialog(themeProvider);
                },
              ),
            ], themeProvider),
            _buildSection('Units', [
              ListTile(
                title: Text(
                  'Measurement Units',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  _selectedUnit,
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  _showUnitDialog(themeProvider);
                },
              ),
            ], themeProvider),
            _buildSection('Admin Configuration', [
              ListTile(
                title: Text(
                  'Admin Email',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: FutureBuilder<String>(
                  future: EmailService.getAdminEmailForDisplay(),
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data ?? 'admin@smartdash.com',
                      style: TextStyle(
                        color:
                            themeProvider.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[600],
                      ),
                    );
                  },
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  _showAdminEmailDialog(themeProvider);
                },
              ),
            ], themeProvider),
            _buildSection('Testing', [
              ListTile(
                title: Text(
                  'Test Notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Trigger test notifications to verify system',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.notifications_active,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = SensorDataRepository();
                  repo.testNotifications();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Test notifications triggered! Check console for debug logs.',
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Notification Thresholds',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CO₂: Critical >1200, Danger >1000, Warning >800 ppm',
                      style: TextStyle(
                        color:
                            themeProvider.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Temperature: Critical >35°C/<15°C, Danger >26°C/<18°C',
                      style: TextStyle(
                        color:
                            themeProvider.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Humidity: Critical <50%/>90%, Danger <60%/>80%',
                      style: TextStyle(
                        color:
                            themeProvider.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                trailing: Icon(
                  Icons.info_outline,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: Text(
                            'Notification Thresholds',
                            style: TextStyle(
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildThresholdInfo('CO₂ Levels', [
                                '🚨 Critical: > 1200 ppm',
                                '⚠️ Danger: > 1000 ppm',
                                '⚠️ Warning: > 800 ppm',
                              ], themeProvider),
                              const SizedBox(height: 16),
                              _buildThresholdInfo('Temperature', [
                                '🚨 Critical: > 35°C or < 15°C',
                                '⚠️ Danger: > 26°C or < 18°C',
                                '✅ Normal: 18°C - 26°C',
                              ], themeProvider),
                              const SizedBox(height: 16),
                              _buildThresholdInfo('Humidity', [
                                '🚨 Critical: < 50% or > 90%',
                                '⚠️ Danger: < 60% or > 80%',
                                '✅ Normal: 60% - 80%',
                              ], themeProvider),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'OK',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.blue[300]
                                          : Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Test Calendar Functionality',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Test date queries for calendar pages',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.calendar_today,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () async {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );
                  await repo.testCalendarFunctionality();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Calendar test completed! Check console for debug logs.',
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Test Firebase Connection',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Test Firebase read/write operations',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.cloud_sync,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () async {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );
                  await repo.testFirebaseConnection();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Firebase connection test completed! Check console for results.',
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Test Force Refresh',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Test manual sensor reading request',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.refresh,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () async {
                  try {
                    // Show loading feedback
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Text('Sending refresh request...'),
                          ],
                        ),
                        duration: Duration(seconds: 2),
                        backgroundColor: Colors.blue,
                      ),
                    );

                    final repo = Provider.of<SensorDataRepository>(
                      context,
                      listen: false,
                    );
                    await repo.requestManualReading();

                    // Show success feedback
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '✅ Refresh request sent! Check Firebase console for refresh_requests node.',
                          ),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 3),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('❌ Error: $e'),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 3),
                        ),
                      );
                    }
                  }
                },
              ),
              ListTile(
                title: Text(
                  'Check Refresh Request Status',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Monitor force refresh requests and their status',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.analytics,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () async {
                  // Show loading dialog
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => AlertDialog(
                          title: Text(
                            'Checking Refresh Requests...',
                            style: TextStyle(
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text(
                                'Analyzing refresh request status...',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                  );

                  try {
                    final repo = Provider.of<SensorDataRepository>(
                      context,
                      listen: false,
                    );

                    final status = await repo.checkRefreshRequestStatus();

                    // Close loading dialog
                    Navigator.of(context).pop();

                    // Show results
                    showDialog(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: Text(
                              'Refresh Request Status',
                              style: TextStyle(
                                color:
                                    themeProvider.isDarkMode
                                        ? Colors.white
                                        : Colors.black87,
                              ),
                            ),
                            content: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    status['message'] ?? 'Unknown status',
                                    style: TextStyle(
                                      color:
                                          themeProvider.isDarkMode
                                              ? Colors.grey[300]
                                              : Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  if (status['status'] == 'success') ...[
                                    Text(
                                      'Total Requests: ${status['total_requests']}',
                                      style: TextStyle(
                                        color:
                                            themeProvider.isDarkMode
                                                ? Colors.grey[300]
                                                : Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      'Pending: ${status['pending']}',
                                      style: TextStyle(
                                        color:
                                            status['pending'] > 0
                                                ? Colors.orange
                                                : (themeProvider.isDarkMode
                                                    ? Colors.grey[300]
                                                    : Colors.grey[600]),
                                      ),
                                    ),
                                    Text(
                                      'Completed: ${status['completed']}',
                                      style: TextStyle(color: Colors.green),
                                    ),
                                    Text(
                                      'Failed: ${status['failed']}',
                                      style: TextStyle(
                                        color:
                                            status['failed'] > 0
                                                ? Colors.red
                                                : (themeProvider.isDarkMode
                                                    ? Colors.grey[300]
                                                    : Colors.grey[600]),
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    if (status['recent_requests'] != null &&
                                        (status['recent_requests'] as List)
                                            .isNotEmpty) ...[
                                      Text(
                                        'Recent Requests:',
                                        style: TextStyle(
                                          color:
                                              themeProvider.isDarkMode
                                                  ? Colors.grey[300]
                                                  : Colors.grey[600],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      ...(status['recent_requests'] as List).map(
                                        (request) => Container(
                                          margin: EdgeInsets.only(bottom: 4),
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color:
                                                themeProvider.isDarkMode
                                                    ? Colors.grey[800]
                                                    : Colors.grey[100],
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'ID: ${request['id']}',
                                                style: TextStyle(
                                                  color:
                                                      themeProvider.isDarkMode
                                                          ? Colors.grey[300]
                                                          : Colors.grey[600],
                                                  fontSize: 12,
                                                  fontFamily: 'monospace',
                                                ),
                                              ),
                                              Text(
                                                'Status: ${request['status']}',
                                                style: TextStyle(
                                                  color:
                                                      request['status'] ==
                                                              'completed'
                                                          ? Colors.green
                                                          : request['status'] ==
                                                              'failed'
                                                          ? Colors.red
                                                          : Colors.orange,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              Text(
                                                'Age: ${request['age_minutes']} minutes ago',
                                                style: TextStyle(
                                                  color:
                                                      themeProvider.isDarkMode
                                                          ? Colors.grey[300]
                                                          : Colors.grey[600],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                  SizedBox(height: 12),
                                  Text(
                                    '💡 Tips:',
                                    style: TextStyle(
                                      color:
                                          themeProvider.isDarkMode
                                              ? Colors.grey[300]
                                              : Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '• Pending requests may indicate ESP32 SSL issues',
                                    style: TextStyle(
                                      color:
                                          themeProvider.isDarkMode
                                              ? Colors.grey[300]
                                              : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '• Check ESP32 serial monitor for SSL errors',
                                    style: TextStyle(
                                      color:
                                          themeProvider.isDarkMode
                                              ? Colors.grey[300]
                                              : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '• Restart ESP32 if many pending requests',
                                    style: TextStyle(
                                      color:
                                          themeProvider.isDarkMode
                                              ? Colors.grey[300]
                                              : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text(
                                  'OK',
                                  style: TextStyle(
                                    color:
                                        themeProvider.isDarkMode
                                            ? Colors.blue[300]
                                            : Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                    );
                  } catch (e) {
                    // Close loading dialog
                    Navigator.of(context).pop();

                    // Show error
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('❌ Failed to check refresh requests: $e'),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 5),
                      ),
                    );
                  }
                },
              ),
              ListTile(
                title: Text(
                  'Test Duplicate Prevention',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Test notification spam prevention',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.block,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );

                  // Test multiple notifications of the same type
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Testing duplicate prevention... Check console logs.',
                      ),
                      duration: Duration(seconds: 2),
                    ),
                  );

                  // Send multiple CO2 notifications quickly
                  for (int i = 0; i < 3; i++) {
                    final testReading = SensorReading(
                      timestamp: DateTime.now(),
                      value: 1100.0, // Danger level
                      type: SensorType.co2,
                    );
                    repo.addReading(testReading, generateNotifications: true);
                  }

                  // Clear notification history after 2 seconds
                  Future.delayed(const Duration(seconds: 2), () {
                    repo.clearNotificationHistory();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '✅ Duplicate prevention test completed! Check console for blocked notifications.',
                        ),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 3),
                      ),
                    );
                  });
                },
              ),
              ListTile(
                title: Text(
                  'Clear Notification History',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Reset duplicate prevention timers',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.clear_all,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );
                  repo.clearNotificationHistory();

                  // Also clear background notification history
                  BackgroundService.clearBackgroundNotificationHistory();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        '✅ Notification history cleared! Duplicate prevention reset.',
                      ),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Test All Sensor Notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Generate test notifications for all sensors',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.sensors,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );

                  // Clear any existing notifications first
                  repo.clearNotifications();

                  // Generate test notifications for all sensor types
                  final testReadings = [
                    // CO2 notifications
                    SensorReading(
                      timestamp: DateTime.now().subtract(
                        const Duration(minutes: 2),
                      ),
                      value: 1100.0, // Danger level
                      type: SensorType.co2,
                    ),
                    SensorReading(
                      timestamp: DateTime.now().subtract(
                        const Duration(minutes: 1),
                      ),
                      value: 900.0, // Warning level
                      type: SensorType.co2,
                    ),

                    // Temperature notifications
                    SensorReading(
                      timestamp: DateTime.now().subtract(
                        const Duration(minutes: 3),
                      ),
                      value: 30.0, // Danger level
                      type: SensorType.temperature,
                    ),
                    SensorReading(
                      timestamp: DateTime.now().subtract(
                        const Duration(minutes: 2),
                      ),
                      value: 40.0, // Critical level
                      type: SensorType.temperature,
                    ),

                    // Humidity notifications
                    SensorReading(
                      timestamp: DateTime.now().subtract(
                        const Duration(minutes: 4),
                      ),
                      value: 55.0, // Danger level
                      type: SensorType.humidity,
                    ),
                    SensorReading(
                      timestamp: DateTime.now().subtract(
                        const Duration(minutes: 3),
                      ),
                      value: 30.0, // Critical level
                      type: SensorType.humidity,
                    ),
                  ];

                  // Add all test readings
                  for (final reading in testReadings) {
                    repo.addReading(reading, generateNotifications: true);
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Generated ${testReadings.length} test notifications for all sensor types!',
                      ),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Debug Notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Show current notification status',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.bug_report,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );

                  final notifications = repo.notifications;
                  final co2Count =
                      notifications
                          .where((n) => n.type == SensorType.co2)
                          .length;
                  final tempCount =
                      notifications
                          .where((n) => n.type == SensorType.temperature)
                          .length;
                  final humidityCount =
                      notifications
                          .where((n) => n.type == SensorType.humidity)
                          .length;

                  showDialog(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: Text(
                            'Notification Debug Info',
                            style: TextStyle(
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Notifications: ${notifications.length}',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'CO₂ Notifications: $co2Count',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Temperature Notifications: $tempCount',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Humidity Notifications: $humidityCount',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Current Sensor Values:',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'CO₂: ${repo.currentCo2?.formattedValue ?? "No data"}',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Temperature: ${repo.currentTemperature?.formattedValue ?? "No data"}',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Humidity: ${repo.currentHumidity?.formattedValue ?? "No data"}',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'OK',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.blue[300]
                                          : Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Force Check Sensor Values',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Force check all sensor values for notifications',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.refresh,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );

                  repo.forceCheckAllSensorValues();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '🔧 Force check completed! Check console for detailed logs.',
                      ),
                      backgroundColor: Colors.blue,
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Test Telegram Connection',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Test Telegram bot integration and send test message',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.telegram,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () async {
                  // Show loading dialog
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => AlertDialog(
                          title: Text(
                            'Testing Telegram Connection...',
                            style: TextStyle(
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text(
                                'Sending test message to Telegram...',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                  );

                  try {
                    // Test Telegram connection
                    final success =
                        await TelegramNotificationService.testConnection();

                    // Close loading dialog
                    Navigator.of(context).pop();

                    // Show result
                    showDialog(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: Text(
                              success
                                  ? '✅ Telegram Test Successful'
                                  : '❌ Telegram Test Failed',
                              style: TextStyle(
                                color:
                                    themeProvider.isDarkMode
                                        ? Colors.white
                                        : Colors.black87,
                              ),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  success
                                      ? 'Test message sent successfully! Check your Telegram chat.'
                                      : 'Failed to send test message. Check the console for detailed error logs.',
                                  style: TextStyle(
                                    color:
                                        themeProvider.isDarkMode
                                            ? Colors.grey[300]
                                            : Colors.grey[600],
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Configuration Status:',
                                  style: TextStyle(
                                    color:
                                        themeProvider.isDarkMode
                                            ? Colors.grey[300]
                                            : Colors.grey[600],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                ...TelegramNotificationService.getConfigurationStatus()
                                    .entries
                                    .map(
                                      (entry) => Text(
                                        '${entry.key}: ${entry.value}',
                                        style: TextStyle(
                                          color:
                                              themeProvider.isDarkMode
                                                  ? Colors.grey[300]
                                                  : Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text(
                                  'OK',
                                  style: TextStyle(
                                    color:
                                        themeProvider.isDarkMode
                                            ? Colors.blue[300]
                                            : Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                    );
                  } catch (e) {
                    // Close loading dialog
                    Navigator.of(context).pop();

                    // Show error
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('❌ Telegram test failed: $e'),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 5),
                      ),
                    );
                  }
                },
              ),
              ListTile(
                title: Text(
                  'Test Time Synchronization',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Verify data timestamps and consistency',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
                trailing: Icon(
                  Icons.schedule,
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                ),
                onTap: () {
                  final repo = Provider.of<SensorDataRepository>(
                    context,
                    listen: false,
                  );

                  // Test time synchronization
                  repo.validateAndSyncTimestamps();
                  repo.ensureDataConsistency();

                  // Show current time info
                  final currentTime = repo.currentMalaysiaTime;
                  final lastUpdate = repo.lastUpdateTime;
                  final formattedUpdate = repo.formattedLastUpdateTime;
                  final detailedUpdate = repo.detailedLastUpdateTime;

                  showDialog(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: Text(
                            'Time Synchronization Test',
                            style: TextStyle(
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Malaysia Time:',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                DateFormat(
                                  'dd/MM/yyyy HH:mm:ss',
                                ).format(currentTime),
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Last Data Update:',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                formattedUpdate,
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                ),
                              ),
                              Text(
                                detailedUpdate,
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Check console for detailed synchronization logs.',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.grey[300]
                                          : Colors.grey[600],
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'OK',
                                style: TextStyle(
                                  color:
                                      themeProvider.isDarkMode
                                          ? Colors.blue[300]
                                          : Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                  );
                },
              ),
            ], themeProvider),
            _buildSection('About', [
              ListTile(
                title: Text(
                  'Version',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  '1.0.0',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                ),
              ),
              ListTile(
                title: Text(
                  'Terms of Service',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                onTap: () {
                  // Navigate to Terms of Service
                },
              ),
              ListTile(
                title: Text(
                  'Privacy Policy',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                onTap: () {
                  // Navigate to Privacy Policy
                },
              ),
            ], themeProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<Widget> children,
    ThemeProvider themeProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color:
                  themeProvider.isDarkMode
                      ? Colors.grey[300]
                      : Colors.grey[600],
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color:
                themeProvider.isDarkMode
                    ? const Color(0xFF2D2D2D)
                    : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  void _showLanguageDialog(ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor:
              themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
          title: Text(
            'Select Language',
            style: TextStyle(
              color: themeProvider.isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'English',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _selectedLanguage = 'English';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUnitDialog(ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor:
              themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
          title: Text(
            'Select Units',
            style: TextStyle(
              color: themeProvider.isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Metric',
                  style: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _selectedUnit = 'Metric';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAdminEmailDialog(ThemeProvider themeProvider) {
    final TextEditingController emailController = TextEditingController();

    // Load current admin email
    EmailService.getAdminEmailForDisplay().then((email) {
      emailController.text = email;
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor:
              themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
          title: Text(
            'Enter Admin Email',
            style: TextStyle(
              color: themeProvider.isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Admin Email',
                  hintText: 'Enter admin email address',
                  labelStyle: TextStyle(
                    color:
                        themeProvider.isDarkMode
                            ? Colors.grey[300]
                            : Colors.grey[600],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color:
                          themeProvider.isDarkMode
                              ? Colors.grey[600]!
                              : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
                  ),
                ),
                style: TextStyle(
                  color:
                      themeProvider.isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[300]
                          : Colors.grey[600],
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isNotEmpty) {
                  await EmailService.setAdminEmail(email);
                  if (mounted) {
                    setState(() {}); // Refresh the UI
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Admin email updated to: $email'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid email address'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text(
                'Save',
                style: TextStyle(
                  color: Colors.blue[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildThresholdInfo(
    String title,
    List<String> thresholds,
    ThemeProvider themeProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color:
                themeProvider.isDarkMode ? Colors.grey[300] : Colors.grey[600],
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...thresholds.map(
          (threshold) => Text(
            threshold,
            style: TextStyle(
              color:
                  themeProvider.isDarkMode
                      ? Colors.grey[300]
                      : Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
