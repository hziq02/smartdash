import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart' show SensorType, SensorDataRepository;
import 'theme_provider.dart';
import 'homepage.dart'
    show SensorCard, HistoryPanel, SensorLineChart, SensorStatsBar;
import 'history_pages.dart';

class TemperaturePage extends StatefulWidget {
  final VoidCallback onRefresh;

  const TemperaturePage({super.key, required this.onRefresh});

  @override
  TemperaturePageState createState() => TemperaturePageState();
}

class TemperaturePageState extends State<TemperaturePage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final repo = SensorDataRepository();
    final tempReadings = repo.getReadings(SensorType.temperature)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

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
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: themeProvider.getSensorGradient(
                              SensorType.temperature,
                              isDark: themeProvider.isDarkMode,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: themeProvider
                                    .getSensorThemeColor(
                                      SensorType.temperature,
                                      isDark: themeProvider.isDarkMode,
                                    )
                                    .withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.device_thermostat,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Latest Temperature Reading',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : const Color(0xFF2D3748),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SensorCard(
                      sensorType: SensorType.temperature,
                      reading: repo.currentTemperature,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: themeProvider
                                .getSensorThemeColor(
                                  SensorType.temperature,
                                  isDark: themeProvider.isDarkMode,
                                )
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.analytics,
                            color: themeProvider.getSensorThemeColor(
                              SensorType.temperature,
                              isDark: themeProvider.isDarkMode,
                            ),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Temperature Statistics (Last 24 Hours)',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : const Color(0xFF2D3748),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SensorStatsBar(
                      sensorType: SensorType.temperature,
                      readings: tempReadings,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: themeProvider
                                .getSensorThemeColor(
                                  SensorType.temperature,
                                  isDark: themeProvider.isDarkMode,
                                )
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.show_chart,
                            color: themeProvider.getSensorThemeColor(
                              SensorType.temperature,
                              isDark: themeProvider.isDarkMode,
                            ),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Temperature Trend Analysis',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : const Color(0xFF2D3748),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SensorLineChart(
                      sensorType: SensorType.temperature,
                      readings: repo.getReadings(SensorType.temperature),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: themeProvider
                                .getSensorThemeColor(
                                  SensorType.temperature,
                                  isDark: themeProvider.isDarkMode,
                                )
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.history,
                            color: themeProvider.getSensorThemeColor(
                              SensorType.temperature,
                              isDark: themeProvider.isDarkMode,
                            ),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Recent Temperature History',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.white
                                      : const Color(0xFF2D3748),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    HistoryPanel(readings: tempReadings),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Tooltip(
            message: 'View History',
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => HistoryPage(
                          elementType: 'temperature',
                          title: 'Temperature',
                        ),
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
                children: [Icon(Icons.history, size: 20), SizedBox(width: 8)],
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
}
