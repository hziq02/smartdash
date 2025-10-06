import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart'
    show SensorType, SensorDataRepository, SensorTypeExtension, SensorReading;
import 'theme_provider.dart';

class TemperaturePage extends StatelessWidget {
  final VoidCallback onRefresh;

  const TemperaturePage({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final repo = SensorDataRepository();
    final readings = repo.getReadings(SensorType.temperature)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Check if data is available
    final hasData = readings.isNotEmpty && repo.currentTemperature != null;

    return Scaffold(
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
              child: const Icon(Icons.thermostat, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Temperature'),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: themeProvider.getSensorGradient(
              SensorType.temperature,
              isDark: themeProvider.isDarkMode,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.getBackgroundGradient(),
        ),
        child: SafeArea(
          child:
              hasData
                  ? _buildContent(readings)
                  : _buildSkeletonContent(themeProvider),
        ),
      ),
    );
  }

  Widget _buildContent(List<dynamic> readings) {
    final typedReadings = readings.cast<SensorReading>();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: typedReadings.length,
      itemBuilder: (context, index) {
        final reading = typedReadings[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: reading.type.themeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(reading.type.icon, color: reading.type.themeColor),
            ),
            title: Text(
              'Temperature: ${reading.formattedValue}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text(
              reading.formattedTimeAndDate,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonContent(ThemeProvider themeProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10, // Show 10 skeleton items
      itemBuilder: (context, index) {
        return _buildSkeletonCard(themeProvider);
      },
    );
  }

  Widget _buildSkeletonCard(ThemeProvider themeProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: _buildSkeletonCircle(40),
        title: _buildSkeletonText(200, 16),
        subtitle: _buildSkeletonText(150, 14),
      ),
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
