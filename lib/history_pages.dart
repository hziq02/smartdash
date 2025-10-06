import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'main.dart' show SensorReading, SensorType, SensorDataRepository;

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

    debugPrint('Fetching readings for date: ${selectedDate.toString()}');
    debugPrint('Element type: ${widget.elementType}');

    // Use the new synchronized method for better time accuracy
    final allReadings = await _repository.getSynchronizedReadingsForDate(
      selectedDate,
    );
    debugPrint('Total readings fetched: ${allReadings.length}');

    // Filter readings by sensor type if not "all"
    if (widget.elementType != 'all') {
      SensorType sensorType;
      switch (widget.elementType) {
        case 'temperature':
          sensorType = SensorType.temperature;
          break;
        case 'humidity':
          sensorType = SensorType.humidity;
          break;
        case 'carbon':
          sensorType = SensorType.co2;
          break;
        default:
          sensorType = SensorType.temperature;
      }
      readingsForDate =
          allReadings.where((reading) => reading.type == sensorType).toList();
      debugPrint(
        'Filtered readings for ${widget.elementType}: ${readingsForDate?.length ?? 0}',
      );
    } else {
      readingsForDate = allReadings;
      debugPrint('Using all readings: ${readingsForDate?.length ?? 0}');
    }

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

  Future<void> _generateAndSharePDF() async {
    try {
      final pdf = pw.Document();
      final dateFormat = DateFormat('MMMM d, yyyy');
      final timeFormat = DateFormat('HH:mm:ss');
      final readings = readingsForDate ?? [];
      final stats = _calculateStats(readings);

      // Add a page to the PDF
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          maxPages: 1000,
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
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(5),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Daily Statistics',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPDFStatBox(
                            'Minimum',
                            stats['min'].toStringAsFixed(1),
                            timeFormat.format(stats['minTime']),
                          ),
                          _buildPDFStatBox(
                            'Maximum',
                            stats['max'].toStringAsFixed(1),
                            timeFormat.format(stats['maxTime']),
                          ),
                          _buildPDFStatBox(
                            'Average',
                            stats['avg'].toStringAsFixed(1),
                            'Daily',
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      pw.Container(
                        padding: const pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(5),
                          ),
                        ),
                        child: pw.Text(
                          'Environmental Condition: ${stats['condition']}',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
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
                    ...readings.map(
                      (reading) => pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(
                              timeFormat.format(reading.timestamp),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(reading.value.toStringAsFixed(2)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
        ),
      );

      // Save the PDF
      final output = await getTemporaryDirectory();
      final fileName = '${widget.title}_${dateFormat.format(selectedDate)}.pdf';
      final file = File('${output.path}/$fileName');

      // Ensure the file is written
      final bytes = await pdf.save();
      await file.writeAsBytes(bytes, flush: true);

      // Verify the file exists
      if (!await file.exists()) {
        throw Exception('Failed to create PDF file');
      }

      // Share the PDF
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
      // Show error message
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

  pw.Widget _buildPDFStatBox(String title, String value, String time) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 5),
          pw.Text(value, style: const pw.TextStyle(fontSize: 16)),
          pw.Text(time, style: const pw.TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final readings = readingsForDate ?? [];
    final stats = _calculateStats(readings);
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} Analysis'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (readings.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () async {
                // Show loading indicator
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
                        Text('Generating PDF report...'),
                      ],
                    ),
                    duration: Duration(seconds: 2),
                    backgroundColor: Colors.blue,
                  ),
                );

                // Generate and share PDF
                try {
                  await _generateAndSharePDF();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              tooltip: 'Download Report',
            ),
        ],
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  // Date Selection Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Summary Cards
                                  _buildSummarySection(stats, timeFormat),
                                  const SizedBox(height: 24),

                                  // Environmental Condition
                                  _buildConditionSection(stats),
                                  const SizedBox(height: 24),

                                  // Data Chart
                                  _buildChartSection(readings),
                                  const SizedBox(height: 24),

                                  // Detailed Data Table
                                  _buildDataTableSection(readings, timeFormat),
                                ],
                              ),
                            ),
                  ),
                ],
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

  Widget _buildChartSection(List<SensorReading> readings) {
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
          const Text(
            'Data Trend',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= readings.length) {
                          return const Text('');
                        }
                        final time = readings[value.toInt()].timestamp;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            DateFormat('HH:mm').format(time),
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  LineChartBarData(
                    spots:
                        readings.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.value,
                          );
                        }).toList(),
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                  ),
                ],
              ),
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
          const Text(
            'Detailed Readings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                // Table Header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Time',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'Value',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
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
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            reading.value.toStringAsFixed(2),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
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

  Color _getConditionColor(String condition) {
    switch (condition) {
      case 'Too Cold':
      case 'Too Hot':
      case 'Too Dry':
      case 'Too Humid':
      case 'Poor Air Quality':
        return Colors.red;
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
        return Icons.wb_sunny;
      case 'Too Dry':
        return Icons.water_drop_outlined;
      case 'Too Humid':
        return Icons.water_drop;
      case 'Poor Air Quality':
        return Icons.air;
      case 'Moderate Air Quality':
        return Icons.air;
      case 'Comfortable':
        return Icons.sentiment_satisfied;
      case 'Good Air Quality':
        return Icons.sentiment_very_satisfied;
      default:
        return Icons.help_outline;
    }
  }
}
