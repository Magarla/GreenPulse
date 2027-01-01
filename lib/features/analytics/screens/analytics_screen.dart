
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../services/garden_database_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  StreamSubscription<DatabaseEvent>? _databaseSubscription;

  bool _firebaseConnected = false;

  double? _soilMoisture;
  double? _temperature;
  double? _humidity;
  double? _waterLevel;

  String _selectedSensor = 'Soil Moisture';

  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _listenToFirebase();
  }

  void _listenToFirebase() {
    _databaseSubscription?.cancel();

    _databaseSubscription =
        GardenDatabaseService.instance.getGardenData().listen(
              (event) {
            final data = event.snapshot.value;

            if (data is! Map) return;

            final sensors = data['sensors'];
            final history = data['history'];

            if (!mounted) return;

            setState(() {
              if (sensors is Map) {
                _soilMoisture =
                    (sensors['soilMoisture'] as num?)?.toDouble();

                _temperature =
                    (sensors['temperature'] as num?)?.toDouble();

                _humidity =
                    (sensors['humidity'] as num?)?.toDouble();

                _waterLevel =
                    (sensors['waterLevel'] as num?)?.toDouble();
              }

              _history = _readHistory(history);
              _firebaseConnected = true;
            });
          },
          onError: (error) {
            if (!mounted) return;

            setState(() {
              _firebaseConnected = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Firebase error: $error'),
              ),
            );
          },
        );
  }

  List<Map<String, dynamic>> _readHistory(dynamic history) {
    if (history is! Map) return [];

    final records = <Map<String, dynamic>>[];

    for (final item in history.values) {
      if (item is Map) {
        records.add(Map<String, dynamic>.from(item));
      }
    }

    records.sort((a, b) {
      final timeA = (a['timestamp'] as num?)?.toDouble() ?? 0;
      final timeB = (b['timestamp'] as num?)?.toDouble() ?? 0;
      return timeA.compareTo(timeB);
    });

    return records;
  }

  @override
  void dispose() {
    _databaseSubscription?.cancel();
    super.dispose();
  }

  String _formatValue(double? value, String unit) {
    if (value == null) return '--';
    return '${value.toStringAsFixed(1)}$unit';
  }

  List<FlSpot> _getChartSpots(String key) {
    final spots = <FlSpot>[];

    for (int i = 0; i < _history.length; i++) {
      final value = (_history[i][key] as num?)?.toDouble();

      if (value != null) {
        spots.add(FlSpot(i.toDouble(), value));
      }
    }

    return spots;
  }

  double _chartMaximum(List<FlSpot> spots) {
    if (spots.isEmpty) return 100;

    final maximum =
    spots.map((spot) => spot.y).reduce(math.max);

    if (_selectedSensor == 'Temperature') {
      return math.max(40, maximum + 5);
    }

    return 100;
  }

  String get _selectedKey {
    switch (_selectedSensor) {
      case 'Temperature':
        return 'temperature';
      case 'Humidity':
        return 'humidity';
      default:
        return 'soilMoisture';
    }
  }

  String get _selectedUnit {
    return _selectedSensor == 'Temperature' ? '°C' : '%';
  }

  double? get _selectedCurrentValue {
    switch (_selectedSensor) {
      case 'Temperature':
        return _temperature;
      case 'Humidity':
        return _humidity;
      default:
        return _soilMoisture;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Garden Analytics',
          style: AppTextStyles.title,
        ),
        actions: [
          IconButton(
            onPressed: _listenToFirebase,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildConnectionCard(),
            const SizedBox(height: 20),

            _buildSummaryCards(),
            const SizedBox(height: 25),

            _buildSectionTitle('Sensor Trends'),
            const SizedBox(height: 12),

            _buildSensorChart(),
            const SizedBox(height: 25),

            _buildSectionTitle('Current Sensor Readings'),
            const SizedBox(height: 12),

            _buildCurrentReadings(),
            const SizedBox(height: 20),

            _buildInformationCard(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Row(
        children: [
          Icon(
            Icons.analytics_outlined,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analytics Data',
                  style: AppTextStyles.title,
                ),
                const SizedBox(height: 4),
                Text(
                  _firebaseConnected
                      ? 'Firebase Connected'
                      : 'Connecting to Firebase...',
                  style: AppTextStyles.subtitle,
                ),
              ],
            ),
          ),
          Icon(
            Icons.circle,
            size: 12,
            color: _firebaseConnected
                ? AppColors.success
                : AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _summaryCard(
          'Soil Moisture',
          _formatValue(_soilMoisture, '%'),
          Icons.grass,
          AppColors.success,
        ),
        _summaryCard(
          'Temperature',
          _formatValue(_temperature, '°C'),
          Icons.thermostat,
          AppColors.warning,
        ),
        _summaryCard(
          'Humidity',
          _formatValue(_humidity, '%'),
          Icons.water_drop,
          AppColors.info,
        ),
        _summaryCard(
          'Water Tank',
          _formatValue(_waterLevel, '%'),
          Icons.water,
          AppColors.primary,
        ),
      ],
    );
  }

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorChart() {
    final spots = _getChartSpots(_selectedKey);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sensor History',
            style: AppTextStyles.title,
          ),
          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            initialValue: _selectedSensor,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Soil Moisture',
                child: Text('Soil Moisture'),
              ),
              DropdownMenuItem(
                value: 'Temperature',
                child: Text('Temperature'),
              ),
              DropdownMenuItem(
                value: 'Humidity',
                child: Text('Humidity'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _selectedSensor = value;
              });
            },
          ),

          const SizedBox(height: 20),

          Text(
            'Current: ${_formatValue(_selectedCurrentValue, _selectedUnit)}',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 18),

          if (spots.length < 2)
            Container(
              height: 170,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.show_chart,
                    size: 38,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Historical data is not available yet.',
                    style: AppTextStyles.subtitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Waiting for timestamped sensor readings.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 210,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: _chartMaximum(spots),
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.lightGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentReadings() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _readingRow(
            'Soil Moisture',
            _formatValue(_soilMoisture, '%'),
            Icons.grass,
          ),
          const Divider(height: 25),
          _readingRow(
            'Temperature',
            _formatValue(_temperature, '°C'),
            Icons.thermostat,
          ),
          const Divider(height: 25),
          _readingRow(
            'Humidity',
            _formatValue(_humidity, '%'),
            Icons.water_drop,
          ),
          const Divider(height: 25),
          _readingRow(
            'Water Tank Level',
            _formatValue(_waterLevel, '%'),
            Icons.water,
          ),
        ],
      ),
    );
  }

  Widget _readingRow(
      String title,
      String value,
      IconData icon,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 13),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: AppColors.primary,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Current readings are loaded from Firebase. '
                  'Historical charts require timestamped sensor records '
                  'under GreenPulse/history. Until ESP32 sends these '
                  'records, historical charts will remain empty.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.title.copyWith(fontSize: 17),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    );
  }
}
