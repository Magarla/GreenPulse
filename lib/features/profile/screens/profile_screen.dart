
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'GreenPulse User';
  String _email = 'user@example.com';
  String _phone = 'Add your phone number';
  String _gardenName = 'My Smart Garden';

  bool _wateringReminders = true;
  bool _soilAlerts = true;
  bool _deviceAlerts = true;
  bool _temperatureInCelsius = true;
  bool _darkMode = AppTheme.themeMode.value == ThemeMode.dark;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Edit personal information
  void _editProfile() {
    final nameController = TextEditingController(text: _name);
    final emailController = TextEditingController(text: _email);
    final phoneController = TextEditingController(
      text: _phone == 'Add your phone number' ? '' : _phone,
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty ||
                    emailController.text.trim().isEmpty) {
                  _showMessage('Name and email are required.');
                  return;
                }

                setState(() {
                  _name = nameController.text.trim();
                  _email = emailController.text.trim();
                  _phone = phoneController.text.trim().isEmpty
                      ? 'Add your phone number'
                      : phoneController.text.trim();
                });

                Navigator.pop(dialogContext);
                _showMessage('Profile updated successfully.');
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );
  }

  // Edit garden name
  void _editGardenName() {
    final controller = TextEditingController(text: _gardenName);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Garden Name'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Enter garden name',
              prefixIcon: Icon(Icons.eco_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;

                setState(() {
                  _gardenName = controller.text.trim();
                });

                Navigator.pop(dialogContext);
                _showMessage('Garden name updated.');
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Change password interface
  void _showChangePassword() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: currentController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (currentController.text.isEmpty ||
                    newController.text.isEmpty ||
                    confirmController.text.isEmpty) {
                  _showMessage('Please complete all password fields.');
                  return;
                }

                if (newController.text.length < 6) {
                  _showMessage(
                    'New password must contain at least 6 characters.',
                  );
                  return;
                }

                if (newController.text != confirmController.text) {
                  _showMessage('New passwords do not match.');
                  return;
                }

                Navigator.pop(dialogContext);
                _showMessage(
                  'Password change requires authentication integration.',
                );
              },
              child: const Text('Update Password'),
            ),
          ],
        );
      },
    );
  }

  // Help and support
  void _showHelp() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Help & Support'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GreenPulse Smart Gardening',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Use GreenPulse to monitor garden conditions, '
                    'manage irrigation schedules and control your '
                    'smart sprinkler.',
              ),
              SizedBox(height: 12),
              Text(
                'For technical support, connect your project '
                    'support email when available.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // About application
  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'GreenPulse',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.eco_rounded,
        color: AppColors.primary,
        size: 40,
      ),
      applicationLegalese: 'Smart Gardening and Automatic Irrigation',
      children: const [
        SizedBox(height: 12),
        Text(
          'GreenPulse is an IoT-based gardening application '
              'designed to monitor environmental conditions and '
              'manage smart irrigation.',
        ),
        SizedBox(height: 8),
        Text(
          'Hardware integration and cloud services are '
              'not active in this demo version.',
        ),
      ],
    );
  }

  // Firebase logout confirmation

  // Firebase logout confirmation
  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Do you want to log out of GreenPulse?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.signOut();

                  if (!mounted || !dialogContext.mounted) {
                    return;
                  }

                  Navigator.pop(dialogContext);
                  widget.onLogout();
                } catch (e) {
                  if (!mounted || !dialogContext.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Logout failed: $e'),
                    ),
                  );
                }
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header
          Text(
            'My Profile',
            style: AppTextStyles.heading.copyWith(fontSize: 23),
          ),
          const SizedBox(height: 5),
          Text(
            'Manage your account and preferences',
            style: AppTextStyles.subtitle,
          ),
          const SizedBox(height: 22),

          // User card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Container(
                  height: 82,
                  width: 82,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white70,
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _editProfile,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          _sectionTitle('Personal Information'),
          const SizedBox(height: 12),
          _infoCard([
            _infoTile(
              Icons.person_outline,
              'Full Name',
              _name,
            ),
            _infoTile(
              Icons.email_outlined,
              'Email Address',
              _email,
            ),
            _infoTile(
              Icons.phone_outlined,
              'Phone Number',
              _phone,
            ),
          ]),

          const SizedBox(height: 25),

          _sectionTitle('Garden Preferences'),
          const SizedBox(height: 12),
          _infoCard([
            ListTile(
              leading: const Icon(
                Icons.eco_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Garden Name'),
              subtitle: Text(_gardenName),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _editGardenName,
            ),
          ]),

          const SizedBox(height: 25),

          _sectionTitle('Notification Preferences'),
          const SizedBox(height: 12),
          _infoCard([
            _switchTile(
              Icons.water_drop_outlined,
              'Watering Reminders',
              'Get reminders for scheduled watering',
              _wateringReminders,
                  (value) => setState(
                    () => _wateringReminders = value,
              ),
            ),
            _switchTile(
              Icons.grass_outlined,
              'Soil Moisture Alerts',
              'Receive low soil moisture alerts',
              _soilAlerts,
                  (value) => setState(
                    () => _soilAlerts = value,
              ),
            ),
            _switchTile(
              Icons.wifi,
              'Device Alerts',
              'Get device connection notifications',
              _deviceAlerts,
                  (value) => setState(
                    () => _deviceAlerts = value,
              ),
            ),
          ]),

          const SizedBox(height: 25),

          _sectionTitle('App Preferences'),
          const SizedBox(height: 12),
          _infoCard([
            _switchTile(
              Icons.thermostat_outlined,
              'Celsius Temperature',
              _temperatureInCelsius
                  ? 'Temperature displayed in °C'
                  : 'Temperature displayed in °F',
              _temperatureInCelsius,
                  (value) => setState(
                    () => _temperatureInCelsius = value,
              ),
            ),
            _switchTile(
              Icons.dark_mode_outlined,
              'Dark Mode',
              _darkMode
                  ? 'Dark mode preference selected'
                  : 'Light mode preference selected',
              _darkMode,
                  (value) {
                setState(() {
                  _darkMode = value;
                });

                AppTheme.themeMode.value =
                value ? ThemeMode.dark : ThemeMode.light;

                _showMessage(
                  value ? 'Dark Mode enabled.' : 'Light Mode enabled.',
                );
              },
            ),
          ]),

          const SizedBox(height: 25),

          _sectionTitle('Account & Support'),
          const SizedBox(height: 12),
          _infoCard([
            _actionTile(
              Icons.lock_outline,
              'Change Password',
              'Update your account password',
              _showChangePassword,
            ),
            _actionTile(
              Icons.help_outline,
              'Help & Support',
              'Get help using GreenPulse',
              _showHelp,
            ),
            _actionTile(
              Icons.info_outline,
              'About GreenPulse',
              'Application information and version',
              _showAbout,
            ),
          ]),

          const SizedBox(height: 25),

          // Logout
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout),
              label: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'GreenPulse • Version 1.0.0',
              style: AppTextStyles.subtitle.copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(height: 5),
          const Center(
            child: Text(
              'Grow Smarter, Live Greener 🌱',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.title.copyWith(fontSize: 16),
    );
  }


  Widget _infoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _infoTile(
      IconData icon,
      String title,
      String value,
      ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(value),
      dense: true,
    );
  }

  Widget _switchTile(
      IconData icon,
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool> onChanged,
      ) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11),
      ),
      value: value,
      activeThumbColor: AppColors.primary,
      onChanged: onChanged,
    );
  }

  Widget _actionTile(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
      ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
