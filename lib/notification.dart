import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartdash/main.dart';
import 'theme_provider.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final repo = SensorDataRepository();
    final notifications = repo.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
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
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final notification = notifications[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color:
                  themeProvider.isDarkMode
                      ? const Color(0xFF2D2D2D)
                      : Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: themeProvider
                        .getSensorThemeColor(
                          notification.type,
                          isDark: themeProvider.isDarkMode,
                        )
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    notification.type.icon,
                    color: themeProvider.getSensorThemeColor(
                      notification.type,
                      isDark: themeProvider.isDarkMode,
                    ),
                  ),
                ),
                title: Text(
                  '${notification.type.displayName} Alert',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color:
                        themeProvider.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Value: ${notification.value} ${notification.type.unit}',
                      style: TextStyle(
                        color:
                            themeProvider.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Time: ${notification.timestamp.toString()}',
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
          },
        ),
      ),
    );
  }
}
