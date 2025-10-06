import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:provider/provider.dart';
import 'main.dart'
    show
        SensorReading,
        SensorType,
        SensorDataRepository,
        SensorTypeExtension,
        NotificationSeverity;
import 'theme_provider.dart';
import 'package:smartdash/carbon.dart';
import 'package:smartdash/humidity.dart';
import 'package:smartdash/temp.dart';
import 'package:smartdash/history.dart';
import 'package:smartdash/settings.dart';
import 'package:smartdash/notification.dart';
import 'login_page.dart';
import 'admin_page.dart';
import 'user_service.dart';
import 'dart:async';

class SensorCard extends StatefulWidget {
  final SensorType sensorType;
  final SensorReading? reading;

  const SensorCard({
    super.key,
    required this.sensorType,
    required this.reading,
  });

  @override
  SensorCardState createState() => SensorCardState();
}

class SensorCardState extends State<SensorCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: () {
        if (widget.reading != null) {
          switch (widget.sensorType) {
            case SensorType.co2:
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder:
                      (context, animation, secondaryAnimation) => Co2Page(
                        onRefresh: () async {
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Text('Requesting fresh sensor data...'),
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
                                    '✅ Refresh request sent! Microcontroller will read sensors.',
                                  ),
                                  backgroundColor: Colors.green,
                                  duration: Duration(seconds: 2),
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
                  transitionsBuilder: (
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                ),
              );
              break;
            case SensorType.temperature:
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder:
                      (
                        context,
                        animation,
                        secondaryAnimation,
                      ) => TemperaturePage(
                        onRefresh: () async {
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Text('Requesting fresh sensor data...'),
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
                                    '✅ Refresh request sent! Microcontroller will read sensors.',
                                  ),
                                  backgroundColor: Colors.green,
                                  duration: Duration(seconds: 2),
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
                  transitionsBuilder: (
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                ),
              );
              break;
            case SensorType.humidity:
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder:
                      (context, animation, secondaryAnimation) => HumidityPage(
                        onRefresh: () async {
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Text('Requesting fresh sensor data...'),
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
                                    '✅ Refresh request sent! Microcontroller will read sensors.',
                                  ),
                                  backgroundColor: Colors.green,
                                  duration: Duration(seconds: 2),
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
                  transitionsBuilder: (
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                ),
              );
              break;
          }
        }
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: themeProvider.getSensorGradient(
                  widget.sensorType,
                  isDark: themeProvider.isDarkMode,
                ),
                boxShadow: [
                  BoxShadow(
                    color: themeProvider
                        .getSensorThemeColor(
                          widget.sensorType,
                          isDark: themeProvider.isDarkMode,
                        )
                        .withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.2),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.sensorType.icon,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.sensorType.displayName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.reading != null
                                ? widget.reading!.formattedValue
                                : 'No data',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.reading != null
                                ? widget.reading!.formattedTimeAndDate
                                : 'No data available',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.reading != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.reading!.statusColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class NotificationPopup extends StatefulWidget {
  final SensorReading reading;
  final VoidCallback onDismiss;

  const NotificationPopup({
    super.key,
    required this.reading,
    required this.onDismiss,
  });

  @override
  NotificationPopupState createState() => NotificationPopupState();
}

class NotificationPopupState extends State<NotificationPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.reading.notificationMessage;
    final severity = widget.reading.notificationSeverity;

    // Determine colors based on severity
    Color primaryColor;
    Color secondaryColor;
    IconData alertIcon;

    switch (severity) {
      case NotificationSeverity.critical:
        primaryColor = const Color(0xFFD32F2F); // Dark red
        secondaryColor = const Color(0xFFEF5350); // Light red
        alertIcon = Icons.warning_rounded;
        break;
      case NotificationSeverity.danger:
        primaryColor = const Color(0xFFE53935); // Red
        secondaryColor = const Color(0xFFEF5350); // Light red
        alertIcon = Icons.warning_rounded;
        break;
      case NotificationSeverity.warning:
        primaryColor = const Color(0xFFFF9800); // Orange
        secondaryColor = const Color(0xFFFFB74D); // Light orange
        alertIcon = Icons.info_outline;
        break;
      case NotificationSeverity.none:
        primaryColor = const Color(0xFF1976D2); // Blue
        secondaryColor = const Color(0xFF42A5F5); // Light blue
        alertIcon = Icons.info;
        break;
    }

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            backgroundColor: Colors.transparent,
            content: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryColor, secondaryColor],
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(alertIcon, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          widget.reading.formattedValue,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Time: ${widget.reading.formattedTimeAndDate}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: widget.onDismiss,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Dismiss',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class NotificationPanel extends StatelessWidget {
  final List<SensorReading> notifications;
  final VoidCallback onClear;
  final Function(SensorReading)? onDeleteNotification;

  const NotificationPanel({
    super.key,
    required this.notifications,
    required this.onClear,
    this.onDeleteNotification,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey[50] ?? Colors.grey.shade50],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.notifications_active,
                        color: Colors.orange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                if (notifications.isNotEmpty)
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1565C0).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        onClear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All notifications cleared'),
                            duration: Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Clear All',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (notifications.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'All systems are running normally',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...notifications.map((notification) {
                String message;
                switch (notification.type) {
                  case SensorType.co2:
                    message = 'High CO₂ Level: ${notification.formattedValue}';
                    break;
                  case SensorType.temperature:
                    message =
                        'High Temperature: ${notification.formattedValue}';
                    break;
                  case SensorType.humidity:
                    message = 'Low Humidity: ${notification.formattedValue}';
                    break;
                }
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        Colors.red[50] ?? Colors.red.shade50,
                        Colors.red[50] ??
                            const Color(
                              0xFFFFEBEE,
                            ), // Fallback for red[25], using a light red shade
                      ],
                    ),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.warning_rounded,
                          color: Colors.red[600],
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.red[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notification.formattedTimeAndDate,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.red[500],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onDeleteNotification != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () {
                              onDeleteNotification!(notification);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Notification deleted'),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red,
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class HistoryPanel extends StatelessWidget {
  final List<SensorReading> readings;

  const HistoryPanel({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    final recentReadings = readings.take(10).toList();

    if (recentReadings.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey[50] ?? Colors.grey.shade50],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
              spreadRadius: -5,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.history, color: Colors.red, size: 32),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No historical data available',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey[50] ?? Colors.grey.shade50],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children:
              recentReadings.asMap().entries.map((entry) {
                final index = entry.key;
                final reading = entry.value;

                return Container(
                  margin: EdgeInsets.only(
                    bottom: index < recentReadings.length - 1 ? 16 : 0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.grey[50],
                    border: Border.all(
                      color: reading.type.themeColor.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: reading.type.themeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          reading.type.icon,
                          color: reading.type.themeColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${reading.type.displayName}: ${reading.formattedValue}',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF2D3748),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              reading.formattedTime,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: reading.statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }
}

class SensorStatsBar extends StatelessWidget {
  final SensorType sensorType;
  final List<SensorReading> readings;

  const SensorStatsBar({
    super.key,
    required this.sensorType,
    required this.readings,
  });

  @override
  Widget build(BuildContext context) {
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');
    final currentTime = tz.TZDateTime.now(malaysiaTimeZone);
    final last24HoursReadings =
        readings.where((reading) {
          return currentTime.difference(reading.timestamp).inHours <= 24;
        }).toList();

    if (last24HoursReadings.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey[50] ?? Colors.grey.shade50],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
              spreadRadius: -5,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No ${sensorType.displayName} data available for the last 24 hours',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final values = last24HoursReadings.map((r) => r.value).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final avgValue = values.reduce((a, b) => a + b) / values.length;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: sensorType.gradient,
        boxShadow: [
          BoxShadow(
            color: sensorType.themeColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.2),
              Colors.white.withValues(alpha: 0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem(
              'MIN',
              sensorType == SensorType.co2
                  ? '${minValue.toInt()}'
                  : sensorType == SensorType.temperature
                  ? minValue.toStringAsFixed(1)
                  : '${minValue.toInt()}',
              Icons.trending_down,
            ),
            _buildStatItem(
              'MAX',
              sensorType == SensorType.co2
                  ? '${maxValue.toInt()}'
                  : sensorType == SensorType.temperature
                  ? maxValue.toStringAsFixed(1)
                  : '${maxValue.toInt()}',
              Icons.trending_up,
            ),
            _buildStatItem(
              'AVG',
              sensorType == SensorType.co2
                  ? '${avgValue.toInt()}'
                  : sensorType == SensorType.temperature
                  ? avgValue.toStringAsFixed(1)
                  : '${avgValue.toInt()}',
              Icons.analytics,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class SensorLineChart extends StatefulWidget {
  final SensorType sensorType;
  final List<SensorReading> readings;

  const SensorLineChart({
    super.key,
    required this.sensorType,
    required this.readings,
  });

  @override
  SensorLineChartState createState() => SensorLineChartState();
}

class SensorLineChartState extends State<SensorLineChart> {
  final int _selectedHours = 24;
  double _minX = 0;
  double _maxX = 0;
  double _minY = 0;
  double _maxY = 0;

  @override
  void initState() {
    super.initState();
    _updateChartBounds();
  }

  void _updateChartBounds() {
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');
    final currentTime = tz.TZDateTime.now(malaysiaTimeZone);
    final filteredReadings =
        widget.readings.where((reading) {
          return currentTime.difference(reading.timestamp).inHours <=
              _selectedHours;
        }).toList();

    if (filteredReadings.isEmpty) {
      _minX = 0;
      _maxX = _selectedHours * 60;
      // Set fixed y-axis for each sensor type
      if (widget.sensorType == SensorType.co2) {
        _minY = 1;
        _maxY = 1800;
      } else if (widget.sensorType == SensorType.temperature) {
        _minY = 1;
        _maxY = 100;
      } else if (widget.sensorType == SensorType.humidity) {
        _minY = 1;
        _maxY = 100;
      } else {
        _minY = 0;
        _maxY = 100;
      }
      return;
    }

    filteredReadings.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final firstTimestamp = filteredReadings.first.timestamp;
    final lastTimestamp = filteredReadings.last.timestamp;
    _maxX = lastTimestamp.difference(firstTimestamp).inMinutes.toDouble();
    _minX = 0;

    // Set fixed y-axis for each sensor type
    if (widget.sensorType == SensorType.co2) {
      _minY = 1;
      _maxY = 1800;
    } else if (widget.sensorType == SensorType.temperature) {
      _minY = 1;
      _maxY = 100;
    } else if (widget.sensorType == SensorType.humidity) {
      _minY = 1;
      _maxY = 100;
    } else {
      // fallback to dynamic
      final values = filteredReadings.map((r) => r.value).toList();
      final minValue = values.reduce((a, b) => a < b ? a : b);
      final maxValue = values.reduce((a, b) => a > b ? a : b);
      double paddingFactor = 0.2;
      double range = maxValue - minValue;
      if (range == 0) range = 1.0;
      _minY = minValue - range * paddingFactor;
      _maxY = maxValue + range * paddingFactor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final malaysiaTimeZone = tz.getLocation('Asia/Kuala_Lumpur');
    final currentTime = tz.TZDateTime.now(malaysiaTimeZone);
    final filteredReadings =
        widget.readings.where((reading) {
          return currentTime.difference(reading.timestamp).inHours <=
              _selectedHours;
        }).toList();

    if (filteredReadings.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey[50] ?? Colors.grey.shade50],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
              spreadRadius: -5,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No ${widget.sensorType.displayName} data available for charting in the last $_selectedHours hours',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    filteredReadings.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final firstTimestamp = filteredReadings.first.timestamp;
    final lastTimestamp = filteredReadings.last.timestamp;
    final timeRangeMinutes =
        lastTimestamp.difference(firstTimestamp).inMinutes.toDouble();

    if (_minX == 0 && _maxX == 0) {
      _minX = 0;
      _maxX = timeRangeMinutes > 0 ? timeRangeMinutes : _selectedHours * 60;
      final values = filteredReadings.map((r) => r.value).toList();
      final minValue = values.reduce((a, b) => a < b ? a : b);
      final maxValue = values.reduce((a, b) => a > b ? a : b);
      double paddingFactor = 0.2;
      double range = maxValue - minValue;
      if (range == 0) range = 1.0;
      _minY = minValue - range * paddingFactor;
      _maxY = maxValue + range * paddingFactor;

      if (widget.sensorType == SensorType.co2) {
        _minY = _minY < 0 ? 0 : _minY;
        _maxY = _maxY > 2000 ? 2000 : _maxY;
      } else if (widget.sensorType == SensorType.temperature) {
        _minY = _minY < 0 ? 0 : _minY;
        _maxY = _maxY > 50 ? 50 : _maxY;
      } else if (widget.sensorType == SensorType.humidity) {
        _minY = _minY < 0 ? 0 : _minY;
        _maxY = _maxY > 100 ? 100 : _maxY;
      }
    }

    double timeInterval;
    if (_maxX <= 60) {
      timeInterval = 10;
    } else if (_maxX <= 360) {
      timeInterval = 30;
    } else if (_maxX <= 1440) {
      timeInterval = 60;
    } else {
      timeInterval = 120;
    }

    double valueInterval;
    if (widget.sensorType == SensorType.co2) {
      valueInterval = (1800 - 1) / 10;
    } else if (widget.sensorType == SensorType.temperature ||
        widget.sensorType == SensorType.humidity) {
      valueInterval = (100 - 1) / 10;
    } else {
      double valueRange = _maxY - _minY;
      valueInterval = valueRange / 8;
    }

    final spots =
        filteredReadings.asMap().entries.map((entry) {
          final reading = entry.value;
          final minutesSinceStart =
              reading.timestamp.difference(firstTimestamp).inMinutes.toDouble();
          return FlSpot(minutesSinceStart, reading.value);
        }).toList();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey[50] ?? Colors.grey.shade50],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.sensorType.themeColor.withValues(
                          alpha: 0.1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.show_chart,
                        color: widget.sensorType.themeColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${widget.sensorType.displayName} Trend',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
              child: Text(
                widget.sensorType.unit,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ClipRect(
              child: SizedBox(
                height: 280,
                child: LineChart(
                  LineChartData(
                    backgroundColor: Colors.transparent,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: true,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey[200]!,
                          strokeWidth: 1,
                          dashArray: [5, 5],
                        );
                      },
                      getDrawingVerticalLine: (value) {
                        return FlLine(
                          color: Colors.grey[200]!,
                          strokeWidth: 1,
                          dashArray: [5, 5],
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: valueInterval,
                          getTitlesWidget: (value, meta) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                value.toStringAsFixed(
                                  widget.sensorType == SensorType.temperature
                                      ? 1
                                      : 0,
                                ),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: timeInterval,
                          getTitlesWidget: (value, meta) {
                            final timestamp = firstTimestamp.add(
                              Duration(minutes: value.toInt()),
                            );
                            return Text(
                              DateFormat('HH:mm', 'ms_MY').format(timestamp),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: Colors.grey[200]!, width: 1),
                    ),
                    minX: _minX,
                    maxX: _maxX,
                    minY: _minY,
                    maxY: _maxY,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: widget.sensorType.themeColor,
                        gradient: LinearGradient(
                          colors: [
                            widget.sensorType.themeColor.withValues(alpha: 0.8),
                            widget.sensorType.themeColor,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        barWidth: 4,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 6,
                              color: widget.sensorType.themeColor,
                              strokeWidth: 3,
                              strokeColor: Colors.white,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              widget.sensorType.themeColor.withValues(
                                alpha: 0.3,
                              ),
                              widget.sensorType.themeColor.withValues(
                                alpha: 0.05,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    lineTouchData: LineTouchData(
                      enabled: true,
                      getTouchedSpotIndicator: (barData, spotIndices) {
                        return spotIndices.map((index) {
                          return TouchedSpotIndicatorData(
                            FlLine(
                              color: widget.sensorType.themeColor,
                              strokeWidth: 3,
                            ),
                            FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 8,
                                  color: widget.sensorType.themeColor,
                                  strokeWidth: 4,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          );
                        }).toList();
                      },
                      touchTooltipData: LineTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipColor: (_) => widget.sensorType.themeColor,
                        tooltipPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        tooltipRoundedRadius: 16,
                        getTooltipItems: (List<FlSpot> touchedSpots) {
                          return touchedSpots.map((spot) {
                            final minutesSinceStart = spot.x;
                            final closestReading = filteredReadings.reduce((
                              a,
                              b,
                            ) {
                              final aDiff =
                                  (a.timestamp
                                              .difference(firstTimestamp)
                                              .inMinutes -
                                          minutesSinceStart)
                                      .abs();
                              final bDiff =
                                  (b.timestamp
                                              .difference(firstTimestamp)
                                              .inMinutes -
                                          minutesSinceStart)
                                      .abs();
                              return aDiff < bDiff ? a : b;
                            });
                            return LineTooltipItem(
                              '${closestReading.formattedValue}\n${closestReading.formattedTime}',
                              const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              children: [
                                TextSpan(
                                  text: '\n${closestReading.formattedDate}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.normal,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationPage extends StatelessWidget {
  final SensorDataRepository repo = SensorDataRepository();

  NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = repo.notifications;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5F7FA), Color(0xFFE8EAF6)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child:
                notifications.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              size: 64,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'All Clear!',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No notifications at this time',
                            style: TextStyle(
                              fontSize: 18,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notification = notifications[index];
                        String message;
                        switch (notification.type) {
                          case SensorType.co2:
                            message =
                                'High CO₂ Level: ${notification.formattedValue}';
                            break;
                          case SensorType.temperature:
                            message =
                                'High Temperature: ${notification.formattedValue}';
                            break;
                          case SensorType.humidity:
                            message =
                                'Low Humidity: ${notification.formattedValue}';
                            break;
                        }
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: [
                                Colors.red[50] ?? Colors.red.shade50,
                                Colors.red[50] ??
                                    const Color(
                                      0xFFFFEBEE,
                                    ), // Fallback for red[25], using a light red shade
                              ],
                            ),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.warning_rounded,
                                  color: Colors.red[600],
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.red[700],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      notification.formattedTimeAndDate,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red[500],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback onRefresh;

  const HomePage({super.key, required this.onRefresh});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _menuAnimationController;
  Timer? _sensorRefreshTimer;
  DateTime _sensorRefreshKey = DateTime.now();

  @override
  void initState() {
    super.initState();
    _menuAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _sensorRefreshTimer = Timer.periodic(const Duration(seconds: 30), (
      _,
    ) async {
      final repo = Provider.of<SensorDataRepository>(context, listen: false);
      await repo.fetchDataFromRealtimeDatabase();
      setState(() {
        _sensorRefreshKey = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _menuAnimationController.dispose();
    _sensorRefreshTimer?.cancel();
    super.dispose();
  }

  void _showMenuDialog(BuildContext context) {
    _menuAnimationController.forward();

    // Get screen dimensions for responsive design
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.height < 700;
    final isVerySmallScreen = screenSize.height < 600;
    final isTinyScreen = screenSize.height < 500;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => AnimatedBuilder(
            animation: _menuAnimationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _menuAnimationController.value,
                child: AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  backgroundColor: Colors.transparent,
                  content: Container(
                    constraints: BoxConstraints(
                      maxHeight: screenSize.height * 0.85,
                      maxWidth: screenSize.width * 0.95,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1565C0).withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(
                      isTinyScreen
                          ? 12
                          : isSmallScreen
                          ? 16
                          : 20,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.all(
                              isTinyScreen
                                  ? 8
                                  : isSmallScreen
                                  ? 10
                                  : 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.menu,
                              color: Colors.white,
                              size:
                                  isTinyScreen
                                      ? 20
                                      : isSmallScreen
                                      ? 22
                                      : 24,
                            ),
                          ),
                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 8
                                    : isSmallScreen
                                    ? 10
                                    : 12,
                          ),
                          Text(
                            'Menu',
                            style: TextStyle(
                              fontSize:
                                  isTinyScreen
                                      ? 16
                                      : isSmallScreen
                                      ? 18
                                      : 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 6
                                    : isSmallScreen
                                    ? 8
                                    : 10,
                          ),
                          Text(
                            'More features coming soon!',
                            style: TextStyle(
                              fontSize:
                                  isTinyScreen
                                      ? 11
                                      : isSmallScreen
                                      ? 12
                                      : 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 12
                                    : isSmallScreen
                                    ? 14
                                    : 16,
                          ),

                          // Menu buttons with responsive sizing
                          _buildMenuButton(
                            context: context,
                            icon: Icons.notifications,
                            label: 'Notifications',
                            onPressed: () {
                              Navigator.pop(context);
                              _menuAnimationController.reset();
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => NotificationPage(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(1.0, 0.0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            },
                            isSmallScreen: isSmallScreen,
                            isVerySmallScreen: isVerySmallScreen,
                            isTinyScreen: isTinyScreen,
                          ),

                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 6
                                    : isSmallScreen
                                    ? 8
                                    : 10,
                          ),

                          _buildMenuButton(
                            context: context,
                            icon: Icons.history,
                            label: 'History',
                            onPressed: () {
                              Navigator.pop(context);
                              _menuAnimationController.reset();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => HistoryPage(
                                        elementType: 'all',
                                        title: 'All History',
                                      ),
                                ),
                              );
                            },
                            isSmallScreen: isSmallScreen,
                            isVerySmallScreen: isVerySmallScreen,
                            isTinyScreen: isTinyScreen,
                          ),

                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 6
                                    : isSmallScreen
                                    ? 8
                                    : 10,
                          ),

                          _buildMenuButton(
                            context: context,
                            icon: Icons.settings,
                            label: 'Settings',
                            onPressed: () {
                              Navigator.pop(context);
                              _menuAnimationController.reset();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsPage(),
                                ),
                              );
                            },
                            isSmallScreen: isSmallScreen,
                            isVerySmallScreen: isVerySmallScreen,
                            isTinyScreen: isTinyScreen,
                          ),

                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 6
                                    : isSmallScreen
                                    ? 8
                                    : 10,
                          ),

                          // Admin page button - only show for admin users
                          FutureBuilder<bool>(
                            future: UserService.isAdmin(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData && snapshot.data == true) {
                                return Column(
                                  children: [
                                    _buildMenuButton(
                                      context: context,
                                      icon: Icons.admin_panel_settings,
                                      label: 'Admin Panel',
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _menuAnimationController.reset();
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) => const AdminPage(),
                                          ),
                                        );
                                      },
                                      isSmallScreen: isSmallScreen,
                                      isVerySmallScreen: isVerySmallScreen,
                                      isTinyScreen: isTinyScreen,
                                    ),
                                    SizedBox(
                                      height:
                                          isTinyScreen
                                              ? 6
                                              : isSmallScreen
                                              ? 8
                                              : 10,
                                    ),
                                  ],
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),

                          _buildMenuButton(
                            context: context,
                            icon: Icons.logout,
                            label: 'Logout',
                            onPressed: () {
                              Navigator.pop(context);
                              _menuAnimationController.reset();
                              // Show confirmation dialog
                              _showLogoutConfirmation(context);
                            },
                            isSmallScreen: isSmallScreen,
                            isVerySmallScreen: isVerySmallScreen,
                            isTinyScreen: isTinyScreen,
                          ),

                          SizedBox(
                            height:
                                isTinyScreen
                                    ? 6
                                    : isSmallScreen
                                    ? 8
                                    : 10,
                          ),

                          _buildMenuButton(
                            context: context,
                            icon: Icons.close,
                            label: 'Close',
                            onPressed: () {
                              Navigator.pop(context);
                              _menuAnimationController.reset();
                            },
                            isSmallScreen: isSmallScreen,
                            isVerySmallScreen: isVerySmallScreen,
                            isTinyScreen: isTinyScreen,
                            isCloseButton: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
    ).then((_) => _menuAnimationController.reset());
  }

  Widget _buildMenuButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isSmallScreen,
    required bool isVerySmallScreen,
    required bool isTinyScreen,
    bool isCloseButton = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1565C0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              isTinyScreen
                  ? 10
                  : isSmallScreen
                  ? 12
                  : 16,
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal:
                isTinyScreen
                    ? 12
                    : isSmallScreen
                    ? 16
                    : 24,
            vertical:
                isTinyScreen
                    ? 8
                    : isSmallScreen
                    ? 10
                    : 12,
          ),
          elevation: 0,
        ),
        child:
            isCloseButton
                ? Text(
                  label,
                  style: TextStyle(
                    fontSize:
                        isTinyScreen
                            ? 12
                            : isSmallScreen
                            ? 14
                            : 16,
                    fontWeight: FontWeight.bold,
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size:
                          isTinyScreen
                              ? 14
                              : isSmallScreen
                              ? 16
                              : 18,
                    ),
                    SizedBox(
                      width:
                          isTinyScreen
                              ? 4
                              : isSmallScreen
                              ? 6
                              : 8,
                    ),
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize:
                              isTinyScreen
                                  ? 12
                                  : isSmallScreen
                                  ? 14
                                  : 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor:
              themeProvider.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: const Color(0xFFE53935), size: 24),
              const SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(
                  color:
                      themeProvider.isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              color:
                  themeProvider.isDarkMode
                      ? Colors.grey[300]
                      : Colors.grey[700],
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color:
                      themeProvider.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                // Clear user data and saved credentials
                await UserService.logout();
                // Navigate back to login page
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<SensorDataRepository>(context);
    final co2Readings = repo.getReadings(SensorType.co2)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final tempReadings = repo.getReadings(SensorType.temperature)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final humidityReadings = repo.getReadings(SensorType.humidity)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Dashboard',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _showMenuDialog(context),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF1565C0,
                                ).withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.menu,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Sensor Readings Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sensor Readings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF1565C0).withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Text('Requesting fresh sensor data...'),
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
                                    '✅ Refresh request sent! Microcontroller will read sensors.',
                                  ),
                                  backgroundColor: Colors.green,
                                  duration: Duration(seconds: 2),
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Refresh',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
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
              // Last Update Time Display
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: Color(0xFF64748B).withOpacity(0.7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Last updated: ${repo.formattedLastUpdateTime}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B).withOpacity(0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: repo.detailedLastUpdateTime,
                    child: Icon(
                      Icons.info_outline,
                      size: 12,
                      color: Color(0xFF64748B).withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Builder(
                key: ValueKey(_sensorRefreshKey),
                builder: (context) {
                  return Column(
                    children: [
                      SensorCard(
                        sensorType: SensorType.co2,
                        reading: repo.currentCo2,
                      ),
                      SensorCard(
                        sensorType: SensorType.temperature,
                        reading: repo.currentTemperature,
                      ),
                      SensorCard(
                        sensorType: SensorType.humidity,
                        reading: repo.currentHumidity,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Info Board Section (Chinese Cabbage Info Card and related)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE3F2FD), Color(0xFFF3E5F5)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.1),
                      blurRadius: 15,
                      offset: Offset(0, 6),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.9),
                        Colors.white.withOpacity(0.7),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF4CAF50).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.eco,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Chinese Cabbage',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                Text(
                                  'Pak choi (Bok Choy) — Brassica rapa subsp. chinensis',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF666666),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Optimal Growing Conditions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildConditionItem(
                              icon: Icons.cloud,
                              title: 'CO₂',
                              value: '400–800 ppm',
                              color: Color(0xFF2196F3),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildConditionItem(
                              icon: Icons.thermostat,
                              title: 'Temperature',
                              value: '15–25°C (root-zone 25°C)',
                              color: Color(0xFFFF5722),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildConditionItem(
                              icon: Icons.water_drop,
                              title: 'Humidity',
                              value: '50–70% RH',
                              color: Color(0xFF03A9F4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildConditionItem(
                              icon: Icons.schedule,
                              title: 'Harvest Time',
                              value: '45–55 days',
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Color(0xFFFF9800).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: Color(0xFFFF9800),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pak choi prefers cool, moist, well-ventilated environments. Use shade, airflow, and smart controls to avoid heat, drought, and excess humidity. Best grown in cooler months in Perlis.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFE65100),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'System Status',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Showing ${repo.notifications.length > 10 ? '10 newest' : 'all'} notifications',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B).withOpacity(0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              NotificationPanel(
                notifications:
                    (repo.notifications.toList()
                          ..sort((a, b) => b.timestamp.compareTo(a.timestamp)))
                        .take(10)
                        .toList(),
                onClear: () {
                  repo.clearNotifications();
                  setState(() {});
                },
                onDeleteNotification: (notification) {
                  repo.deleteNotification(notification);
                  setState(() {});
                },
              ),
              const SizedBox(height: 32),
              const Text(
                'Recent History',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              HistoryPanel(
                readings: [
                  ...co2Readings.take(5),
                  ...tempReadings.take(5),
                  ...humidityReadings.take(5),
                ]..sort((a, b) => b.timestamp.compareTo(a.timestamp)),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Tooltip(
            message: 'View Notifications',
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder:
                        (context, animation, secondaryAnimation) =>
                            NotificationPage(),
                    transitionsBuilder: (
                      context,
                      animation,
                      secondaryAnimation,
                      child,
                    ) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      );
                    },
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                fixedSize: const Size(80, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.2),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications, size: 20),
                  SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Tooltip(
            message: 'Refresh Data',
            child: ElevatedButton(
              onPressed: widget.onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                fixedSize: const Size(80, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.2),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Icon(Icons.refresh, size: 20), SizedBox(width: 8)],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
