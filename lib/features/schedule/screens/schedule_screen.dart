
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  TimeOfDay _wateringTime = const TimeOfDay(
    hour: 6,
    minute: 0,
  );

  int _duration = 15;

  bool _scheduleEnabled = true;

  final List<String> _days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final Set<String> _selectedDays = {
    'Mon',
    'Wed',
    'Fri',
  };

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _wateringTime,
    );

    if (selected != null) {
      setState(() {
        _wateringTime = selected;
      });
    }
  }

  void _saveSchedule() {
    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one watering day.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _scheduleEnabled
              ? 'Irrigation schedule saved successfully!'
              : 'Irrigation schedule disabled.',
        ),
      ),
    );
  }

  String get _formattedTime {
    return _wateringTime.format(context);
  }

  String get _nextSchedule {
    if (!_scheduleEnabled) {
      return 'Schedule is currently disabled';
    }

    if (_selectedDays.isEmpty) {
      return 'No watering days selected';
    }

    return '$_formattedTime • ${_selectedDays.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Irrigation Schedule',
          style: AppTextStyles.title,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(),
            const SizedBox(height: 25),
            _buildSectionTitle('Watering Settings'),
            const SizedBox(height: 14),
            _buildTimeCard(),
            const SizedBox(height: 15),
            _buildDurationCard(),
            const SizedBox(height: 25),
            _buildSectionTitle('Select Watering Days'),
            const SizedBox(height: 14),
            _buildDaysCard(),
            const SizedBox(height: 25),
            _buildNextScheduleCard(),
            const SizedBox(height: 25),
            _buildSaveButton(),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Demo Mode • Schedule is stored only in this screen.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.title.copyWith(fontSize: 17),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_rounded,
            color: Colors.white,
            size: 38,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Automatic Irrigation',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _scheduleEnabled ? 'Enabled' : 'Disabled',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _scheduleEnabled,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.secondary,
            onChanged: (value) {
              setState(() {
                _scheduleEnabled = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          _iconContainer(Icons.access_time, AppColors.info),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Watering Start Time',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _formattedTime,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: _selectTime,
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconContainer(Icons.timer_outlined, AppColors.warning),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Watering Duration',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '$_duration min',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Slider(
            value: _duration.toDouble(),
            min: 5,
            max: 60,
            divisions: 11,
            activeColor: AppColors.primary,
            label: '$_duration minutes',
            onChanged: (value) {
              setState(() {
                _duration = value.round();
              });
            },
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '5 minutes',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '60 minutes',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDaysCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose the days for automatic watering.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: _days.map((day) {
              final selected = _selectedDays.contains(day);

              return FilterChip(
                label: Text(day),
                selected: selected,
                selectedColor: AppColors.lightGreen,
                checkmarkColor: AppColors.primary,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      _selectedDays.add(day);
                    } else {
                      _selectedDays.remove(day);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedDays.addAll(_days);
                  });
                },
                child: const Text('Select All'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedDays.clear();
                  });
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextScheduleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.secondary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.event_available,
                color: AppColors.primary,
              ),
              SizedBox(width: 10),
              Text(
                'Schedule Summary',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            _nextSchedule,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Watering duration: $_duration minutes',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _saveSchedule,
        icon: const Icon(Icons.save_outlined),
        label: const Text('Save Irrigation Schedule'),
      ),
    );
  }

  Widget _iconContainer(IconData icon, Color color) {
    return Container(
      height: 45,
      width: 45,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        icon,
        color: color,
        size: 24,
      ),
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

