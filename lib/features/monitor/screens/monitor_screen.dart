
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../services/garden_database_service.dart';

class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key});

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  StreamSubscription<DatabaseEvent>? _databaseSubscription;

  double soilMoisture = 62;
  double temperature = 27;
  double humidity = 68;
  double waterLevel = 78;

  bool deviceConnected = false;
  bool firebaseConnected = false;

  String? databaseError;

  DateTime lastUpdated = DateTime.now();

  final List<FlSpot> _moistureHistory = [
    const FlSpot(0, 55),
    const FlSpot(1, 58),
    const FlSpot(2, 56),
    const FlSpot(3, 61),
    const FlSpot(4, 59),
    const FlSpot(5, 62),
  ];

  int _sampleCount = 6;

  @override
  void initState() {
    super.initState();
    _listenToFirebase();
  }

  // Listen to Firebase Realtime Database
  void _listenToFirebase() {
    _databaseSubscription?.cancel();

    setState(() {
      firebaseConnected = false;
      databaseError = null;
    });

    _databaseSubscription =
        GardenDatabaseService.instance.getGardenData().listen(
              (event) {
            if (!mounted) return;

            final data = event.snapshot.value;

            if (data is! Map) {
              setState(() {
                firebaseConnected = false;
                databaseError = 'No GreenPulse data found.';
              });
              return;
            }

            final sensors = data['sensors'];

            if (sensors is! Map) {
              setState(() {
                firebaseConnected = false;
                databaseError = 'Sensor data is missing.';
              });
              return;
            }

            setState(() {
              soilMoisture =
                  (sensors['soilMoisture'] as num?)?.toDouble() ??
                      soilMoisture;

              temperature =
                  (sensors['temperature'] as num?)?.toDouble() ??
                      temperature;

              humidity =
                  (sensors['humidity'] as num?)?.toDouble() ??
                      humidity;

              waterLevel =
                  (sensors['waterLevel'] as num?)?.toDouble() ??
                      waterLevel;

              firebaseConnected = true;
              databaseError = null;
              lastUpdated = DateTime.now();

              // Update moisture history
              _moistureHistory.add(
                FlSpot(_sampleCount.toDouble(), soilMoisture),
              );

              _sampleCount++;

              if (_moistureHistory.length > 12) {
                _moistureHistory.removeAt(0);

                for (int i = 0; i < _moistureHistory.length; i++) {
                  _moistureHistory[i] = FlSpot(
                    i.toDouble(),
                    _moistureHistory[i].y,
                  );
                }

                _sampleCount = _moistureHistory.length;
              }
            });
          },
          onError: (error) {
            if (!mounted) return;

            setState(() {
              firebaseConnected = false;
              databaseError = 'Unable to connect to Firebase.';
            });
          },
        );
  }

  @override
  void dispose() {
    _databaseSubscription?.cancel();
    super.dispose();
  }

  String get formattedTime {
    final hour = lastUpdated.hour.toString().padLeft(2, '0');
    final minute = lastUpdated.minute.toString().padLeft(2, '0');
    final second = lastUpdated.second.toString().padLeft(2, '0');

    return '$hour:$minute:$second';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Live Monitoring',
          style: AppTextStyles.title,
        ),
        actions: [
          IconButton(
            onPressed: _listenToFirebase,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Firebase connection',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildConnectionCard(),

            const SizedBox(height: 22),

            Text(
              'Garden Sensors',
              style: AppTextStyles.title,
            ),

            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
              children: [
                _buildSensorGauge(
                  title: 'Soil Moisture',
                  value: soilMoisture,
                  unit: '%',
                  icon: Icons.water_drop_rounded,
                  color: Colors.blue,
                ),

                _buildSensorGauge(
                  title: 'Temperature',
                  value: temperature,
                  unit: '°C',
                  icon: Icons.thermostat_rounded,
                  color: Colors.orange,
                  maximum: 50,
                ),

                _buildSensorGauge(
                  title: 'Humidity',
                  value: humidity,
                  unit: '%',
                  icon: Icons.cloud_rounded,
                  color: Colors.teal,
                ),

                _buildSensorGauge(
                  title: 'Water Tank',
                  value: waterLevel,
                  unit: '%',
                  icon: Icons.water_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              'Soil Moisture History',
              style: AppTextStyles.title,
            ),

            const SizedBox(height: 12),

            _buildChartCard(),

            const SizedBox(height: 22),

            Text(
              'Garden Conditions',
              style: AppTextStyles.title,
            ),

            const SizedBox(height: 12),

            _buildConditionCard(
              icon: Icons.water_drop_rounded,
              title: 'Soil Condition',
              value: soilMoisture < 40 ? 'Needs Water' : 'Good',
              color: soilMoisture < 40
                  ? Colors.orange
                  : AppColors.success,
            ),

            const SizedBox(height: 10),

            _buildConditionCard(
              icon: Icons.thermostat_rounded,
              title: 'Temperature Condition',
              value: temperature > 35
                  ? 'High Temperature'
                  : 'Normal',
              color: temperature > 35
                  ? Colors.orange
                  : AppColors.success,
            ),

            const SizedBox(height: 10),

            _buildConditionCard(
              icon: Icons.water_rounded,
              title: 'Water Tank Condition',
              value: waterLevel < 20
                  ? 'Low Water Level'
                  : 'Sufficient',
              color: waterLevel < 20
                  ? Colors.red
                  : AppColors.success,
            ),

            const SizedBox(height: 18),

            Center(
              child: Text(
                firebaseConnected
                    ? 'Firebase sensor data • Last updated: $formattedTime'
                    : 'Waiting for Firebase data...',
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Firebase and ESP32 connection status card
  Widget _buildConnectionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            firebaseConnected
                ? Icons.cloud_done_rounded
                : Icons.cloud_off_rounded,
            color: firebaseConnected
                ? AppColors.primary
                : Colors.red,
            size: 30,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  firebaseConnected
                      ? 'Firebase Connected'
                      : 'Firebase Not Connected',
                  style: AppTextStyles.title.copyWith(
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  firebaseConnected
                      ? 'Demo sensor data received • ESP32 not connected'
                      : databaseError ?? 'Connecting to Firebase...',
                  style: AppTextStyles.subtitle,
                ),
              ],
            ),
          ),

          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: firebaseConnected
                  ? Colors.green
                  : Colors.red,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  // Sensor gauge card
  Widget _buildSensorGauge({
    required String title,
    required double value,
    required String unit,
    required IconData icon,
    required Color color,
    double maximum = 100,
  }) {
    final progress = (value / maximum).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 25,
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: 86,
              height: 86,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: AppColors.border,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),

                  Text(
                    '${value.toStringAsFixed(0)}$unit',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Soil moisture history chart
  Widget _buildChartCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 18, 12),
        child: SizedBox(
          height: 210,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: 100,

              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 20,
              ),

              borderData: FlBorderData(show: false),

              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),

                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),

                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    interval: 20,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toInt()}%',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      );
                    },
                  ),
                ),

                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 25,
                    interval: 2,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        'T${value.toInt() + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      );
                    },
                  ),
                ),
              ),

              lineBarsData: [
                LineChartBarData(
                  spots: _moistureHistory,
                  isCurved: true,
                  color: AppColors.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.secondary.withValues(
                      alpha: 0.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Garden condition card
  Widget _buildConditionCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: color,
          ),
        ),

        title: Text(
          title,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        trailing: Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
