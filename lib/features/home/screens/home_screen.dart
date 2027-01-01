
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../monitor/screens/monitor_screen.dart';
import '../../control/screens/control_screen.dart';
import '../../analytics/screens/analytics_screen.dart';
import '../../schedule/screens/schedule_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../garden/screens/garden_screen.dart';
import '../../device/screens/device_management_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../ota/screens/ota_screen.dart';
class HomeScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  bool _sprinklerOn = false;
  bool _automaticMode = true;

  final double soilMoisture = 62;
  final double temperature = 27;
  final double humidity = 68;
  final double waterTank = 78;

  final List<Map<String, dynamic>> _activities = [
    {
      'icon': Icons.water_drop,
      'title': 'Soil moisture updated',
      'subtitle': 'Soil moisture is currently 62%',
      'time': 'Just now',
      'color': AppColors.info,
    },
    {
      'icon': Icons.eco,
      'title': 'Garden status healthy',
      'subtitle': 'All monitored conditions look good',
      'time': '10 min ago',
      'color': AppColors.success,
    },
    {
      'icon': Icons.wifi,
      'title': 'Device connection',
      'subtitle': 'Displaying simulated device status',
      'time': '30 min ago',
      'color': AppColors.warning,
    },
  ];

  // Sprinkler control
  void _toggleSprinkler(bool value) {
    if (_automaticMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Switch to Manual mode to control the sprinkler.',
          ),
        ),
      );
      return;
    }

    if (value && waterTank < 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Low water level! Please refill the tank.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _sprinklerOn = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Sprinkler turned ON (Demo).'
              : 'Sprinkler turned OFF (Demo).',
        ),
      ),
    );
  }

  // Operating mode
  void _changeOperatingMode(bool automatic) {
    setState(() {
      _automaticMode = automatic;

      if (automatic) {
        _sprinklerOn = false;
      }
    });
  }

  // Open Notifications
  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  // Open Profile
  void _openProfile() {
    setState(() {
      _selectedIndex = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _buildSelectedScreen(),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // Screen navigation
  Widget _buildSelectedScreen() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();

      case 1:
        return const MonitorScreen();

      case 2:
        return const ControlScreen();

      case 3:
        return const AnalyticsScreen();

      case 4:
        return ProfileScreen(
          onLogout: widget.onLogout,
        );

      case 5:
        return const ScheduleScreen();

      case 6:
        return const GardenScreen();

      case 7:
        return const DeviceManagementScreen();

      case 8:
        return const OtaScreen();

      default:
        return _buildDashboard();
    }
  }

  // Dashboard
  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 25),
          _buildGardenOverview(),
          const SizedBox(height: 25),
          _buildSectionTitle(
            'Garden Monitoring',
            'View sensor readings',
          ),
          const SizedBox(height: 15),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.08,
            children: [
              _buildSensorCard(
                title: 'Soil Moisture',
                value: '${soilMoisture.toInt()}%',
                icon: Icons.water_drop_outlined,
                color: AppColors.info,
                progress: soilMoisture / 100,
                subtitle: 'Optimal level',
              ),
              _buildSensorCard(
                title: 'Temperature',
                value: '${temperature.toInt()}°C',
                icon: Icons.thermostat_rounded,
                color: AppColors.warning,
                progress: 0.65,
                subtitle: 'Normal temperature',
              ),
              _buildSensorCard(
                title: 'Air Humidity',
                value: '${humidity.toInt()}%',
                icon: Icons.air_rounded,
                color: const Color(0xFF009688),
                progress: humidity / 100,
                subtitle: 'Good humidity',
              ),
              _buildSensorCard(
                title: 'Water Tank',
                value: '${waterTank.toInt()}%',
                icon: Icons.water_outlined,
                color: AppColors.primary,
                progress: waterTank / 100,
                subtitle: 'Water available',
              ),
            ],
          ),
          const SizedBox(height: 25),
          _buildSectionTitle(
            'Garden Conditions',
            'Current status',
          ),
          const SizedBox(height: 15),
          _buildConditionsCard(),
          const SizedBox(height: 25),
          _buildSectionTitle(
            'Sprinkler Control',
            'Manage watering',
          ),
          const SizedBox(height: 15),
          _buildSprinklerCard(),
          const SizedBox(height: 25),
          _buildSectionTitle(
            'Quick Actions',
            'Manage your garden',
          ),
          const SizedBox(height: 15),
          _buildQuickActions(),
          const SizedBox(height: 25),
          _buildSectionTitle(
            'Recent Activity',
            'Latest updates',
          ),
          const SizedBox(height: 15),
          _buildRecentActivity(),
          const SizedBox(height: 15),
          Center(
            child: Text(
              'Demo Mode • Sensor values are simulated',
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Header
  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning 👋',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 5),
              Text(
                'Welcome to your Garden',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'My Smart Garden',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        _headerIconButton(
          icon: Icons.notifications_outlined,
          tooltip: 'Notifications',
          onPressed: _openNotifications,
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: _openProfile,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_outline,
              color: AppColors.primary,
              size: 28,
            ),
          ),
        ),
      ],
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 45,
      width: 45,
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(15),
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(
          icon,
          color: AppColors.primary,
          size: 25,
        ),
      ),
    );
  }

  // Garden overview
  Widget _buildGardenOverview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your Garden Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: Color(0xFF9EF5A8),
                      size: 9,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Demo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Icon(
                Icons.eco_rounded,
                color: Colors.white,
                size: 38,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Garden is looking healthy!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your plants are growing well.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white30),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _OverviewItem(
                icon: Icons.local_florist,
                value: '12',
                label: 'Plants',
              ),
              _OverviewItem(
                icon: Icons.water_drop,
                value: '78%',
                label: 'Water',
              ),
              _OverviewItem(
                icon: Icons.wb_sunny,
                value: '27°C',
                label: 'Temperature',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.title.copyWith(fontSize: 17),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          subtitle,
          style: AppTextStyles.subtitle.copyWith(fontSize: 11),
        ),
      ],
    );
  }

  // Sensor card
  Widget _buildSensorCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double progress,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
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
              Icon(icon, color: color, size: 21),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.border,
              color: color,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Garden conditions
  Widget _buildConditionsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _conditionRow(
            Icons.cloud_outlined,
            'Rain Detection',
            'No Rain',
            AppColors.info,
          ),
          const Divider(height: 25),
          _conditionRow(
            Icons.water_outlined,
            'Water Flow',
            _sprinklerOn ? 'Active (simulated)' : 'Inactive',
            AppColors.primary,
          ),
          const Divider(height: 25),
          _conditionRow(
            Icons.wifi,
            'Device Status',
            'Simulated',
            AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _conditionRow(
      IconData icon,
      String title,
      String value,
      Color color,
      ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: AppTextStyles.body),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Sprinkler control
  Widget _buildSprinklerCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: AppColors.primary,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Garden Sprinkler',
                      style: AppTextStyles.title.copyWith(
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _sprinklerOn ? 'ON • Simulated' : 'OFF • Simulated',
                      style: TextStyle(
                        color: _sprinklerOn
                            ? AppColors.success
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _sprinklerOn,
                activeThumbColor: AppColors.primary,
                onChanged: _toggleSprinkler,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Operating Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('Auto'),
                    icon: Icon(Icons.auto_mode, size: 15),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('Manual'),
                    icon: Icon(Icons.touch_app, size: 15),
                  ),
                ],
                selected: {_automaticMode},
                onSelectionChanged: (selection) {
                  _changeOperatingMode(selection.first);
                },
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Hardware is not connected. Sprinkler operations are simulated.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // Quick Actions
  Widget _buildQuickActions() {
    final actions = [
      {
        'icon': Icons.memory_rounded,
        'title': 'Devices',
        'color': AppColors.info,
      },
      {
        'icon': Icons.settings,
        'title': 'Irrigation',
        'color': AppColors.primary,
      },
      {
        'icon': Icons.calendar_month,
        'title': 'Schedule',
        'color': AppColors.warning,
      },
      {
        'icon': Icons.monitor_heart,
        'title': 'Monitoring',
        'color': const Color(0xFF009688),
      },
      {
        'icon': Icons.local_florist_outlined,
        'title': 'My Garden',
        'color': AppColors.success,
      },
      {
        'icon': Icons.system_update_alt_rounded,
        'title': 'OTA Firmware',
        'color': AppColors.warning,
      },
    ];

    const destinations = [7, 2, 5, 1, 6, 8];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 360 ? 3 : 5;

        return GridView.builder(
          itemCount: actions.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 10,
            childAspectRatio: columns == 3 ? 1.0 : 0.75,
          ),
          itemBuilder: (context, index) {
            final action = actions[index];
            final color = action['color'] as Color;

            return InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {
                setState(() {
                  _selectedIndex = destinations[index];
                });
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      action['icon'] as IconData,
                      color: color,
                      size: 23,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    action['title'] as String,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Recent activity
  Widget _buildRecentActivity() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: _activities.map((activity) {
          final color = activity['color'] as Color;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    activity['icon'] as IconData,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activity['subtitle'] as String,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  activity['time'] as String,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // Bottom navigation
  Widget _buildBottomNavigation() {
    const items = [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.monitor_heart_outlined),
        activeIcon: Icon(Icons.monitor_heart),
        label: 'Monitor',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.water_drop_outlined),
        activeIcon: Icon(Icons.water_drop),
        label: 'Control',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.analytics_outlined),
        activeIcon: Icon(Icons.analytics),
        label: 'Analytics',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    final bottomIndex = _selectedIndex <= 4 ? _selectedIndex : 0;

    return BottomNavigationBar(
      currentIndex: bottomIndex,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      selectedFontSize: 11,
      unselectedFontSize: 10,
      items: items,
    );
  }
}

// Garden overview item
class _OverviewItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _OverviewItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 21),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
