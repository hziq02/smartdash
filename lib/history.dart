import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'main.dart'
    show SensorReading, SensorType, SensorDataRepository, SensorTypeExtension;
import 'theme_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class HistoryPage extends StatefulWidget {
  final String elementType;
  final String title;

  const HistoryPage({
    super.key,
    required this.elementType,
    required this.title,
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime selectedDate = DateTime.now();
  final SensorDataRepository _repository = SensorDataRepository();

  List<SensorReading>? readingsForDate;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchReadings();
  }

  Future<void> _fetchReadings() async {
    setState(() => isLoading = true);

    debugPrint(
      'History.dart - Fetching readings for date: ${selectedDate.toString()}',
    );
    debugPrint('History.dart - Element type: ${widget.elementType}');

    readingsForDate = await _repository.fetchReadingsForDate(selectedDate);

    debugPrint(
      'History.dart - Total readings fetched: ${readingsForDate?.length ?? 0}',
    );

    setState(() => isLoading = false);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      _fetchReadings();
    }
  }

  Map<String, dynamic> _calculateStats(List<SensorReading> readings) {
    if (readings.isEmpty) {
      return {
        'min': 0.0,
        'max': 0.0,
        'avg': 0.0,
        'minTime': DateTime.now(),
        'maxTime': DateTime.now(),
        'condition': 'No Data',
      };
    }

    double min = readings.first.value;
    double max = readings.first.value;
    double sum = 0;
    DateTime minTime = readings.first.timestamp;
    DateTime maxTime = readings.first.timestamp;

    for (var reading in readings) {
      if (reading.value < min) {
        min = reading.value;
        minTime = reading.timestamp;
      }
      if (reading.value > max) {
        max = reading.value;
        maxTime = reading.timestamp;
      }
      sum += reading.value;
    }

    double avg = sum / readings.length;
    String condition = '';

    if (widget.elementType == 'temperature') {
      if (avg < 18) {
        condition = 'Too Cold';
      } else if (avg > 26) {
        condition = 'Too Hot';
      } else {
        condition = 'Comfortable';
      }
    } else if (widget.elementType == 'humidity') {
      if (avg < 30) {
        condition = 'Too Dry';
      } else if (avg > 60) {
        condition = 'Too Humid';
      } else {
        condition = 'Comfortable';
      }
    } else if (widget.elementType == 'carbon') {
      if (avg > 1000) {
        condition = 'Poor Air Quality';
      } else if (avg > 800) {
        condition = 'Moderate Air Quality';
      } else {
        condition = 'Good Air Quality';
      }
    }

    return {
      'min': min,
      'max': max,
      'avg': avg,
      'minTime': minTime,
      'maxTime': maxTime,
      'condition': condition,
    };
  }

  // Calculate comprehensive daily stats for all sensor types
  Map<String, Map<String, dynamic>> _calculateDailySummary() {
    final co2Readings = _repository.getReadings(SensorType.co2);
    final tempReadings = _repository.getReadings(SensorType.temperature);
    final humidityReadings = _repository.getReadings(SensorType.humidity);

    // Filter readings for selected date
    final co2ForDate =
        co2Readings.where((reading) {
          final readingDate = reading.timestamp;
          return readingDate.year == selectedDate.year &&
              readingDate.month == selectedDate.month &&
              readingDate.day == selectedDate.day;
        }).toList();

    final tempForDate =
        tempReadings.where((reading) {
          final readingDate = reading.timestamp;
          return readingDate.year == selectedDate.year &&
              readingDate.month == selectedDate.month &&
              readingDate.day == selectedDate.day;
        }).toList();

    final humidityForDate =
        humidityReadings.where((reading) {
          final readingDate = reading.timestamp;
          return readingDate.year == selectedDate.year &&
              readingDate.month == selectedDate.month &&
              readingDate.day == selectedDate.day;
        }).toList();

    return {
      'co2': _calculateSensorStats(co2ForDate, 'co2'),
      'temperature': _calculateSensorStats(tempForDate, 'temperature'),
      'humidity': _calculateSensorStats(humidityForDate, 'humidity'),
    };
  }

  Map<String, dynamic> _calculateSensorStats(
    List<SensorReading> readings,
    String sensorType,
  ) {
    if (readings.isEmpty) {
      return {
        'min': 0.0,
        'max': 0.0,
        'avg': 0.0,
        'minTime': DateTime.now(),
        'maxTime': DateTime.now(),
        'condition': 'No Data',
        'readingsCount': 0,
        'status': 'No Data',
        'statusColor': Colors.grey,
      };
    }

    double min = readings.first.value;
    double max = readings.first.value;
    double sum = 0;
    DateTime minTime = readings.first.timestamp;
    DateTime maxTime = readings.first.timestamp;

    for (var reading in readings) {
      if (reading.value < min) {
        min = reading.value;
        minTime = reading.timestamp;
      }
      if (reading.value > max) {
        max = reading.value;
        maxTime = reading.timestamp;
      }
      sum += reading.value;
    }

    double avg = sum / readings.length;
    String condition = '';
    Color statusColor = Colors.grey;

    if (sensorType == 'temperature') {
      if (avg < 18) {
        condition = 'Too Cold';
        statusColor = Colors.blue;
      } else if (avg > 26) {
        condition = 'Too Hot';
        statusColor = Colors.red;
      } else {
        condition = 'Comfortable';
        statusColor = Colors.green;
      }
    } else if (sensorType == 'humidity') {
      if (avg < 30) {
        condition = 'Too Dry';
        statusColor = Colors.orange;
      } else if (avg > 60) {
        condition = 'Too Humid';
        statusColor = Colors.purple;
      } else {
        condition = 'Comfortable';
        statusColor = Colors.green;
      }
    } else if (sensorType == 'co2') {
      if (avg > 1000) {
        condition = 'Poor Air Quality';
        statusColor = Colors.red;
      } else if (avg > 800) {
        condition = 'Moderate Air Quality';
        statusColor = Colors.orange;
      } else {
        condition = 'Good Air Quality';
        statusColor = Colors.green;
      }
    }

    return {
      'min': min,
      'max': max,
      'avg': avg,
      'minTime': minTime,
      'maxTime': maxTime,
      'condition': condition,
      'readingsCount': readings.length,
      'status': condition,
      'statusColor': statusColor,
    };
  }

  Color _getConditionColor(String condition) {
    switch (condition) {
      case 'Too Cold':
      case 'Too Dry':
      case 'Poor Air Quality':
        return Colors.red;
      case 'Too Hot':
      case 'Too Humid':
      case 'Moderate Air Quality':
        return Colors.orange;
      case 'Comfortable':
      case 'Good Air Quality':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getConditionIcon(String condition) {
    switch (condition) {
      case 'Too Cold':
        return Icons.ac_unit;
      case 'Too Hot':
        return Icons.whatshot;
      case 'Too Dry':
        return Icons.water_drop_outlined;
      case 'Too Humid':
        return Icons.water_drop;
      case 'Poor Air Quality':
        return Icons.air;
      case 'Moderate Air Quality':
        return Icons.air_outlined;
      case 'Good Air Quality':
        return Icons.eco;
      case 'Comfortable':
        return Icons.sentiment_satisfied;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final readings = readingsForDate ?? [];
    final stats = _calculateStats(readings);
    final timeFormat = DateFormat('HH:mm:ss');
    final dateFormat = DateFormat('MMMM d, yyyy');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            tooltip: 'Download PDF',
            onPressed: _generateAndSharePDF,
          ),
        ],
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: themeProvider.getAppBarGradient(),
          ),
        ),
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(
                decoration: BoxDecoration(
                  gradient: themeProvider.getBackgroundGradient(),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Date Header
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              dateFormat.format(selectedDate),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () => _selectDate(context),
                              icon: const Icon(Icons.calendar_today),
                              label: const Text('Select Date'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.blue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main Content
                      Expanded(
                        child:
                            readings.isEmpty
                                ? _buildEmptyState()
                                : SingleChildScrollView(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Comprehensive Daily Summary
                                      _buildComprehensiveDailySummary(),
                                      const SizedBox(height: 24),

                                      // Download button
                                      _buildDownloadButton(),
                                      const SizedBox(height: 16),

                                      // Per-type split detailed readings
                                      _buildDataTableSection(
                                        _getAllReadingsForDate(),
                                        timeFormat,
                                      ),
                                    ],
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.analytics_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Data Available',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Select a different date to view analysis',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(
    Map<String, dynamic> stats,
    DateFormat timeFormat,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Summary',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Minimum',
                stats['min'].toStringAsFixed(1),
                timeFormat.format(stats['minTime']),
                Icons.arrow_downward,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Maximum',
                stats['max'].toStringAsFixed(1),
                timeFormat.format(stats['maxTime']),
                Icons.arrow_upward,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Average',
                stats['avg'].toStringAsFixed(1),
                'Daily',
                Icons.calculate,
                Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionSection(Map<String, dynamic> stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getConditionColor(stats['condition']).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getConditionColor(stats['condition']).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getConditionColor(
                stats['condition'],
              ).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getConditionIcon(stats['condition']),
              color: _getConditionColor(stats['condition']),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Environmental Condition',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stats['condition'],
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getConditionColor(stats['condition']),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTableSection(
    List<SensorReading> readings,
    DateFormat timeFormat,
  ) {
    // Split readings by type
    final co2Readings =
        readings.where((r) => r.type == SensorType.co2).toList();
    final tempReadings =
        readings.where((r) => r.type == SensorType.temperature).toList();
    final humidityReadings =
        readings.where((r) => r.type == SensorType.humidity).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSingleDataTable(
          'CO₂ Readings',
          co2Readings,
          timeFormat,
          icon: Icons.air,
          color: const Color(0xFF2196F3),
        ),
        const SizedBox(height: 24),
        _buildSingleDataTable(
          'Temperature Readings',
          tempReadings,
          timeFormat,
          icon: Icons.thermostat,
          color: const Color(0xFFE53935),
        ),
        const SizedBox(height: 24),
        _buildSingleDataTable(
          'Humidity Readings',
          humidityReadings,
          timeFormat,
          icon: Icons.water_drop,
          color: const Color(0xFF4CAF50),
        ),
      ],
    );
  }

  Widget _buildSingleDataTable(
    String title,
    List<SensorReading> readings,
    DateFormat timeFormat, {
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                readings.isEmpty
                    ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.grey[600],
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'No data available for this date',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                    : Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Time',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Value',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Table Rows
                        ...readings.map(
                          (reading) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.1),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    timeFormat.format(reading.timestamp),
                                    style: const TextStyle(
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text(
                                    reading.formattedValue,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildComprehensiveDailySummary() {
    final dailySummary = _calculateDailySummary();
    final timeFormat = DateFormat('HH:mm:ss');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.analytics,
                  color: Color(0xFF1565C0),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Daily Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // CO₂ Summary
          _buildSensorSummaryCard(
            'CO₂',
            dailySummary['co2']!,
            Icons.air,
            const Color(0xFF2196F3),
            timeFormat,
          ),
          const SizedBox(height: 16),

          // Temperature Summary
          _buildSensorSummaryCard(
            'Temperature',
            dailySummary['temperature']!,
            Icons.thermostat,
            const Color(0xFFE53935),
            timeFormat,
          ),
          const SizedBox(height: 16),

          // Humidity Summary
          _buildSensorSummaryCard(
            'Humidity',
            dailySummary['humidity']!,
            Icons.water_drop,
            const Color(0xFF4CAF50),
            timeFormat,
          ),
        ],
      ),
    );
  }

  Widget _buildSensorSummaryCard(
    String sensorName,
    Map<String, dynamic> stats,
    IconData icon,
    Color color,
    DateFormat timeFormat,
  ) {
    final hasData = stats['readingsCount'] > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sensorName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      '${stats['readingsCount']} readings',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: stats['statusColor'].withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  stats['status'],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: stats['statusColor'],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (hasData) ...[
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Min',
                    _formatValue(sensorName, stats['min']),
                    timeFormat.format(stats['minTime']),
                    Icons.arrow_downward,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    'Max',
                    _formatValue(sensorName, stats['max']),
                    timeFormat.format(stats['maxTime']),
                    Icons.arrow_upward,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    'Avg',
                    _formatValue(sensorName, stats['avg']),
                    'Daily',
                    Icons.calculate,
                    Colors.green,
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[600], size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'No data available for this date',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 8, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  String _formatValue(String sensorName, double value) {
    switch (sensorName) {
      case 'CO₂':
        return '${value.toInt()} ppm';
      case 'Temperature':
        return '${value.toStringAsFixed(1)}°C';
      case 'Humidity':
        return '${value.toInt()}%';
      default:
        return value.toStringAsFixed(1);
    }
  }

  // Add this helper to always get all readings for the date
  List<SensorReading> _getAllReadingsForDate() {
    final allReadings = [
      ..._repository.getReadings(SensorType.co2),
      ..._repository.getReadings(SensorType.temperature),
      ..._repository.getReadings(SensorType.humidity),
    ];
    return allReadings.where((reading) {
        final readingDate = reading.timestamp;
        return readingDate.year == selectedDate.year &&
            readingDate.month == selectedDate.month &&
            readingDate.day == selectedDate.day;
      }).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  // Download button for PDF export
  Widget _buildDownloadButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton.icon(
        onPressed: _generateAndSharePDF,
        icon: const Icon(Icons.download, size: 18),
        label: const Text('Download PDF'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  // PDF export function for all per-type data
  Future<void> _generateAndSharePDF() async {
    try {
      final pdf = pw.Document();
      final dateFormat = DateFormat('MMMM d, yyyy');
      final timeFormat = DateFormat('HH:mm:ss');
      final co2Readings =
          _getAllReadingsForDate()
              .where((r) => r.type == SensorType.co2)
              .toList();
      final tempReadings =
          _getAllReadingsForDate()
              .where((r) => r.type == SensorType.temperature)
              .toList();
      final humidityReadings =
          _getAllReadingsForDate()
              .where((r) => r.type == SensorType.humidity)
              .toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          maxPages: 1000, // Increased from 100 to handle large datasets
          build:
              (context) => [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    '${widget.title} History Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Date: ${dateFormat.format(selectedDate)}',
                  style: pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 20),
                // CO2 Table
                _buildPDFTypeTable('CO₂ Readings', co2Readings, timeFormat),
                pw.SizedBox(height: 20),
                // Temperature Table
                _buildPDFTypeTable(
                  'Temperature Readings',
                  tempReadings,
                  timeFormat,
                ),
                pw.SizedBox(height: 20),
                // Humidity Table
                _buildPDFTypeTable(
                  'Humidity Readings',
                  humidityReadings,
                  timeFormat,
                ),
              ],
        ),
      );

      final output = await getTemporaryDirectory();
      final fileName = '${widget.title}_${dateFormat.format(selectedDate)}.pdf';
      final file = File('${output.path}/$fileName');
      final bytes = await pdf.save();
      await file.writeAsBytes(bytes, flush: true);
      if (!await file.exists()) {
        throw Exception('Failed to create PDF file');
      }
      if (context.mounted) {
        final currentContext = context;
        try {
          await Share.shareXFiles(
            [XFile(file.path)],
            text:
                '${widget.title} History Report for ${dateFormat.format(selectedDate)}',
            subject: '${widget.title} History Report',
          );
        } catch (shareError) {
          if (currentContext.mounted) {
            ScaffoldMessenger.of(currentContext).showSnackBar(
              SnackBar(
                content: Text('Error sharing PDF: $shareError'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        final currentContext = context;
        ScaffoldMessenger.of(currentContext).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  pw.Widget _buildPDFTypeTable(
    String title,
    List<SensorReading> readings,
    DateFormat timeFormat,
  ) {
    // Limit the number of readings to prevent too many pages
    final maxReadings = 500; // Limit to 500 readings per sensor type
    final limitedReadings =
        readings.length > maxReadings
            ? readings.take(maxReadings).toList()
            : readings;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
        ),
        if (readings.length > maxReadings)
          pw.Text(
            'Note: Showing first $maxReadings readings (${readings.length} total available)',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(5),
                  child: pw.Text(
                    'Time',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(5),
                  child: pw.Text(
                    'Value',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
              ],
            ),
            ...limitedReadings.map(
              (reading) => pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(timeFormat.format(reading.timestamp)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(reading.formattedValue),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (readings.isEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(
              'No data available for this date',
              style: const pw.TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }
}
