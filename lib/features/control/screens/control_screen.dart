
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../services/garden_database_service.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  bool _isAutomatic = false;
  bool _sprinklerOn = false;
  bool _firebaseConnected = false;

  double _moistureThreshold = 30;
  double _wateringDuration = 10;

  double _soilMoisture = 62;
  double _waterLevel = 78;

  StreamSubscription<DatabaseEvent>? _databaseSubscription;

  bool get _lowWater => _waterLevel < 20;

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
            final motor = data['motor'];
            final irrigation = data['irrigation'];

            if (!mounted) return;

            setState(() {
              if (sensors is Map) {
                _soilMoisture =
                    (sensors['soilMoisture'] as num?)?.toDouble() ??
                        _soilMoisture;

                _waterLevel =
                    (sensors['waterLevel'] as num?)?.toDouble() ??
                        _waterLevel;
              }

              if (motor is Map) {
                // Latest requested motor command.
                _sprinklerOn = motor['command'] == 'ON';
              }

              if (irrigation is Map) {
                _isAutomatic = irrigation['mode'] == 'AUTO';

                _moistureThreshold =
                    (irrigation['threshold'] as num?)?.toDouble() ??
                        _moistureThreshold;

                _wateringDuration =
                    (irrigation['wateringDuration'] as num?)?.toDouble() ??
                        _wateringDuration;
              }

              _firebaseConnected = true;
            });
          },
          onError: (error) {
            if (!mounted) return;

            setState(() {
              _firebaseConnected = false;
            });

            _showMessage('Firebase error: $error');
          },
        );
  }

  @override
  void dispose() {
    _databaseSubscription?.cancel();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _toggleSprinkler(bool value) async {
    if (_isAutomatic) {
      _showMessage(
        'Switch to Manual mode to control the sprinkler.',
      );
      return;
    }

    if (!_firebaseConnected) {
      _showMessage('Firebase is not connected.');
      return;
    }

    if (value && _lowWater) {
      _showMessage(
        'Low water level! Please refill the water tank.',
      );
      return;
    }

    try {
      await GardenDatabaseService.instance.updateMotorCommand(value);

      if (!mounted) return;

      setState(() {
        _sprinklerOn = value;
      });

      _showMessage(
        value
            ? 'Motor ON command saved to Firebase.'
            : 'Motor OFF command saved to Firebase.',
      );
    } catch (e) {
      _showMessage('Unable to update motor: $e');
    }
  }

  Future<void> _changeMode(bool automatic) async {
    if (!_firebaseConnected) {
      _showMessage('Firebase is not connected.');
      return;
    }

    try {
      await GardenDatabaseService.instance.updateIrrigationMode(
        automatic ? 'AUTO' : 'MANUAL',
      );

      if (automatic) {
        await GardenDatabaseService.instance.updateMotorCommand(false);
      }

      if (!mounted) return;

      setState(() {
        _isAutomatic = automatic;

        if (automatic) {
          _sprinklerOn = false;
        }
      });

      _showMessage(
        automatic
            ? 'Automatic mode saved to Firebase.'
            : 'Manual mode saved to Firebase.',
      );
    } catch (e) {
      _showMessage('Unable to update mode: $e');
    }
  }

  // Save all irrigation settings to Firebase.
  Future<void> _saveSettings() async {
    if (!_firebaseConnected) {
      _showMessage('Firebase is not connected.');
      return;
    }

    try {
      await GardenDatabaseService.instance.updateThreshold(
        _moistureThreshold.round(),
      );

      await GardenDatabaseService.instance.updateWateringDuration(
        _wateringDuration.round(),
      );

      await GardenDatabaseService.instance.updateIrrigationMode(
        _isAutomatic ? 'AUTO' : 'MANUAL',
      );

      if (!mounted) return;

      _showMessage('All irrigation settings saved to Firebase.');
    } catch (e) {
      _showMessage('Unable to save settings: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Sprinkler Control',
          style: AppTextStyles.title,
        ),
        actions: [
          IconButton(
            onPressed: () {
              _listenToFirebase();
              _showMessage('Refreshing Firebase data...');
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildConnectionCard(),
              const SizedBox(height: 20),

              _buildModeSelector(),
              const SizedBox(height: 20),

              _buildSprinklerCard(),
              const SizedBox(height: 20),

              _buildSectionTitle('Irrigation Settings'),
              const SizedBox(height: 12),

              _buildMoistureSlider(),
              const SizedBox(height: 14),

              _buildDurationSlider(),
              const SizedBox(height: 20),

              _buildSectionTitle('Device Status'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildStatusCard(
                      title: 'Motor Command',
                      value: _sprinklerOn ? 'ON' : 'OFF',
                      icon: Icons.water,
                      active: _sprinklerOn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatusCard(
                      title: 'Water Valve',
                      value: _sprinklerOn ? 'OPEN' : 'CLOSED',
                      icon: Icons.water_drop_outlined,
                      active: _sprinklerOn,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              _buildWaterTankCard(),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveSettings,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Irrigation Settings'),
                ),
              ),

              const SizedBox(height: 16),

              _buildInformationCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi,
            color: AppColors.primary,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Firebase Connection',
                  style: AppTextStyles.title,
                ),
                const SizedBox(height: 4),
                Text(
                  _firebaseConnected
                      ? 'Firebase Connected • ESP32 Not Connected'
                      : 'Connecting to Firebase...',
                  style: AppTextStyles.subtitle,
                ),
              ],
            ),
          ),
          Icon(
            Icons.circle,
            color: _firebaseConnected
                ? AppColors.primary
                : AppColors.warning,
            size: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Control Mode'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: _modeButton(
                  title: 'Manual',
                  icon: Icons.touch_app,
                  selected: !_isAutomatic,
                  onTap: () => _changeMode(false),
                ),
              ),
              Expanded(
                child: _modeButton(
                  title: 'Automatic',
                  icon: Icons.auto_mode,
                  selected: _isAutomatic,
                  onTap: () => _changeMode(true),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _isAutomatic
              ? 'Automatic mode selected. Automatic watering requires ESP32 integration.'
              : 'Manual mode selected. Use the button below to control your sprinkler.',
          style: AppTextStyles.subtitle,
        ),
      ],
    );
  }

  Widget _modeButton({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? Colors.white
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSprinklerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _sprinklerOn
                  ? AppColors.lightGreen
                  : AppColors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.water_drop_rounded,
              size: 55,
              color: _sprinklerOn
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _sprinklerOn ? 'Sprinkler is ON' : 'Sprinkler is OFF',
            style: AppTextStyles.heading,
          ),
          const SizedBox(height: 6),
          Text(
            _sprinklerOn
                ? 'ON command saved in Firebase.'
                : 'OFF command saved in Firebase.',
            style: AppTextStyles.subtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isAutomatic
                  ? null
                  : () => _toggleSprinkler(!_sprinklerOn),
              style: ElevatedButton.styleFrom(
                backgroundColor: _sprinklerOn
                    ? AppColors.error
                    : AppColors.primary,
                disabledBackgroundColor: Colors.grey.shade400,
              ),
              icon: Icon(
                _sprinklerOn
                    ? Icons.stop_circle_outlined
                    : Icons.play_circle_outline,
              ),
              label: Text(
                _sprinklerOn
                    ? 'Turn OFF Sprinkler'
                    : 'Turn ON Sprinkler',
                style: AppTextStyles.button,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoistureSlider() {
    return _settingsCard(
      title: 'Soil Moisture Threshold',
      subtitle:
      'Watering threshold: ${_moistureThreshold.round()}%',
      icon: Icons.grass,
      child: Column(
        children: [
          Slider(
            value: _moistureThreshold.clamp(20.0, 80.0),
            min: 20,
            max: 80,
            divisions: 60,
            activeColor: AppColors.primary,
            label: '${_moistureThreshold.round()}%',
            onChanged: (value) {
              setState(() {
                _moistureThreshold = value;
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('20%', style: AppTextStyles.subtitle),
              Text(
                'Current soil: ${_soilMoisture.round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('80%', style: AppTextStyles.subtitle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSlider() {
    return _settingsCard(
      title: 'Watering Duration',
      subtitle:
      '${_wateringDuration.round()} minutes per session',
      icon: Icons.timer_outlined,
      child: Column(
        children: [
          Slider(
            value: _wateringDuration.clamp(1.0, 30.0),
            min: 1,
            max: 30,
            divisions: 29,
            activeColor: AppColors.primary,
            label: '${_wateringDuration.round()} min',
            onChanged: (value) {
              setState(() {
                _wateringDuration = value;
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1 min', style: AppTextStyles.subtitle),
              Text('30 min', style: AppTextStyles.subtitle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _settingsCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.title),
                    const SizedBox(height: 3),
                    Text(subtitle, style: AppTextStyles.subtitle),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required String title,
    required String value,
    required IconData icon,
    required bool active,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: active
                ? AppColors.primary
                : AppColors.textSecondary,
            size: 27,
          ),
          const SizedBox(height: 12),
          Text(title, style: AppTextStyles.subtitle),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: active
                  ? AppColors.primary
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterTankCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _lowWater
              ? AppColors.error
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.water,
                color: _lowWater
                    ? AppColors.error
                    : AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Water Tank Level',
                  style: AppTextStyles.title,
                ),
              ),
              Text(
                '${_waterLevel.round()}%',
                style: AppTextStyles.title,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_waterLevel / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppColors.border,
              color: _lowWater
                  ? AppColors.error
                  : AppColors.primary,
            ),
          ),
          if (_lowWater) ...[
            const SizedBox(height: 10),
            const Text(
              'Warning: Water level is low. Refill the tank.',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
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
              'Firebase commands are saved successfully when connected. '
                  'Actual pump and valve control requires ESP32 firmware, '
                  'a suitable relay driver, and properly connected hardware. '
                  'The displayed motor state is the requested command, '
                  'not confirmation of physical motor operation.',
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
      style: AppTextStyles.title,
    );
  }
}
