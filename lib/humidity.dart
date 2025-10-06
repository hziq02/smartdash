import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart' show SensorType, SensorDataRepository, SensorReading;
import 'theme_provider.dart';
import 'homepage.dart'
    show SensorCard, HistoryPanel, SensorLineChart, SensorStatsBar;
import 'history_pages.dart';

class HumidityPage extends StatefulWidget {
  final VoidCallback onRefresh;

  const HumidityPage({super.key, required this.onRefresh});

  @override
  HumidityPageState createState() => HumidityPageState();
}

class HumidityPageState extends State<HumidityPage>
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
    final humidityReadings = repo.getReadings(SensorType.humidity)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Check if data is available
    final hasData = humidityReadings.isNotEmpty && repo.currentHumidity != null;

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
              child: const Icon(Icons.water_drop, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Humidity'),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: themeProvider.getSensorGradient(
              SensorType.humidity,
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
                child:
                    hasData
                        ? _buildContent(themeProvider, repo, humidityReadings)
                        : _buildSkeletonContent(themeProvider),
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
                          elementType: 'humidity',
                          title: 'Humidity',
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

  Widget _buildContent(
    ThemeProvider themeProvider,
    SensorDataRepository repo,
    List<SensorReading> humidityReadings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: themeProvider.getSensorGradient(
                  SensorType.humidity,
                  isDark: themeProvider.isDarkMode,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: themeProvider
                        .getSensorThemeColor(
                          SensorType.humidity,
                          isDark: themeProvider.isDarkMode,
                        )
                        .withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.opacity, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Latest Humidity Reading',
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
          sensorType: SensorType.humidity,
          reading: repo.currentHumidity,
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: themeProvider
                    .getSensorThemeColor(
                      SensorType.humidity,
                      isDark: themeProvider.isDarkMode,
                    )
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.analytics,
                color: themeProvider.getSensorThemeColor(
                  SensorType.humidity,
                  isDark: themeProvider.isDarkMode,
                ),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Humidity Statistics (Last 24 Hours)',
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
          sensorType: SensorType.humidity,
          readings: humidityReadings,
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: themeProvider
                    .getSensorThemeColor(
                      SensorType.humidity,
                      isDark: themeProvider.isDarkMode,
                    )
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.show_chart,
                color: themeProvider.getSensorThemeColor(
                  SensorType.humidity,
                  isDark: themeProvider.isDarkMode,
                ),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Humidity Trend Analysis',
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
          sensorType: SensorType.humidity,
          readings: repo.getReadings(SensorType.humidity),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: themeProvider
                    .getSensorThemeColor(
                      SensorType.humidity,
                      isDark: themeProvider.isDarkMode,
                    )
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.history,
                color: themeProvider.getSensorThemeColor(
                  SensorType.humidity,
                  isDark: themeProvider.isDarkMode,
                ),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Recent Humidity History',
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
        HistoryPanel(readings: humidityReadings),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSkeletonContent(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header skeleton
        _buildSkeletonHeader(themeProvider),
        const SizedBox(height: 20),

        // Sensor card skeleton
        _buildSkeletonSensorCard(themeProvider),
        const SizedBox(height: 32),

        // Statistics section skeleton
        _buildSkeletonSection(themeProvider, 'Statistics'),
        const SizedBox(height: 20),
        _buildSkeletonStatsBar(themeProvider),
        const SizedBox(height: 32),

        // Chart section skeleton
        _buildSkeletonSection(themeProvider, 'Trend Analysis'),
        const SizedBox(height: 20),
        _buildSkeletonChart(themeProvider),
        const SizedBox(height: 32),

        // History section skeleton
        _buildSkeletonSection(themeProvider, 'Recent History'),
        const SizedBox(height: 20),
        _buildSkeletonHistory(themeProvider),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSkeletonHeader(ThemeProvider themeProvider) {
    return Row(
      children: [
        _buildSkeletonCircle(48),
        const SizedBox(width: 16),
        Expanded(child: _buildSkeletonText(200, 24)),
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
                _buildSkeletonText(120, 16),
                const SizedBox(height: 8),
                _buildSkeletonText(80, 24),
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

  Widget _buildSkeletonSection(ThemeProvider themeProvider, String title) {
    return Row(
      children: [
        _buildSkeletonCircle(48),
        const SizedBox(width: 16),
        Expanded(child: _buildSkeletonText(200, 20)),
      ],
    );
  }

  Widget _buildSkeletonStatsBar(ThemeProvider themeProvider) {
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
        children: List.generate(
          4,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index < 3 ? 16 : 0),
            child: Row(
              children: [
                _buildSkeletonText(80, 16),
                const Spacer(),
                _buildSkeletonText(60, 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonChart(ThemeProvider themeProvider) {
    return Container(
      height: 200,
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
        children: [
          _buildSkeletonText(120, 16),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonHistory(ThemeProvider themeProvider) {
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
        children: List.generate(
          5,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index < 4 ? 12 : 0),
            child: _buildSkeletonHistoryItem(),
          ),
        ),
      ),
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
