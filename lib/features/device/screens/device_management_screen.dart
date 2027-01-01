
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DeviceManagementScreen extends StatefulWidget {
  const DeviceManagementScreen({super.key});

  @override
  State<DeviceManagementScreen> createState() =>
      _DeviceManagementScreenState();
}

class _DeviceManagementScreenState
    extends State<DeviceManagementScreen> {
  bool _bluetoothConnected = false;
  bool _wifiConnected = false;
  bool _isScanning = false;

  final String _deviceName = 'ESP32 DevKit V1';

  void _scanBluetooth() async {
    setState(() {
      _isScanning = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isScanning = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Demo scan completed. Real Bluetooth scanning will be added next.',
        ),
      ),
    );
  }

  void _toggleBluetooth() {
    setState(() {
      _bluetoothConnected = !_bluetoothConnected;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _bluetoothConnected
              ? 'Bluetooth demo connected.'
              : 'Bluetooth demo disconnected.',
        ),
      ),
    );
  }

  void _toggleWifi() {
    setState(() {
      _wifiConnected = !_wifiConnected;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _wifiConnected
              ? 'Wi-Fi demo connected.'
              : 'Wi-Fi demo disconnected.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Device Management',
          style: AppTextStyles.title.copyWith(fontSize: 18),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDeviceOverview(),

            const SizedBox(height: 25),

            _buildSectionTitle('Connection Settings'),

            const SizedBox(height: 15),

            _buildBluetoothCard(),

            const SizedBox(height: 15),

            _buildWifiCard(),

            const SizedBox(height: 25),

            _buildSectionTitle('Device Information'),

            const SizedBox(height: 15),

            _buildInformationCard(),

            const SizedBox(height: 25),

            _buildCommunicationCard(),

            const SizedBox(height: 20),

            Center(
              child: Text(
                'Demo Mode • ESP32 hardware is not connected',
                textAlign: TextAlign.center,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Device overview
  Widget _buildDeviceOverview() {
    final bool connected =
        _bluetoothConnected || _wifiConnected;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            height: 75,
            width: 75,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.memory_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'ESP32 DevKit V1',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            connected ? 'Demo Connected' : 'Not Connected',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 9,
                  color: connected
                      ? const Color(0xFF9EF5A8)
                      : Colors.orangeAccent,
                ),
                const SizedBox(width: 7),
                Text(
                  connected ? 'Connection Active' : 'Waiting for connection',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Section title
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.title.copyWith(
        fontSize: 17,
      ),
    );
  }

  // Bluetooth card
  Widget _buildBluetoothCard() {
    return _buildConnectionCard(
      icon: Icons.bluetooth,
      title: 'Bluetooth',
      subtitle: _bluetoothConnected
          ? 'ESP32 demo connection active'
          : 'Connect using Bluetooth',
      connected: _bluetoothConnected,
      buttonText: _bluetoothConnected ? 'Disconnect' : 'Connect',
      onPressed: _toggleBluetooth,
      trailing: IconButton(
        tooltip: 'Scan Bluetooth devices',
        onPressed: _isScanning ? null : _scanBluetooth,
        icon: _isScanning
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : const Icon(
          Icons.refresh,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // Wi-Fi card
  Widget _buildWifiCard() {
    return _buildConnectionCard(
      icon: Icons.wifi,
      title: 'Wi-Fi',
      subtitle: _wifiConnected
          ? 'Garden network demo connected'
          : 'Connect ESP32 through Wi-Fi',
      connected: _wifiConnected,
      buttonText: _wifiConnected ? 'Disconnect' : 'Connect',
      onPressed: _toggleWifi,
      trailing: const Icon(
        Icons.router_outlined,
        color: AppColors.primary,
        size: 25,
      ),
    );
  }

  // Reusable connection card
  Widget _buildConnectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool connected,
    required String buttonText,
    required VoidCallback onPressed,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              trailing,
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(
                connected
                    ? Icons.link_off
                    : Icons.link,
                size: 18,
              ),
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: connected
                    ? AppColors.error
                    : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Device information
  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          _informationRow(
            'Device Name',
            _deviceName,
            Icons.memory,
          ),
          const Divider(height: 24),
          _informationRow(
            'Controller',
            'ESP32',
            Icons.developer_board,
          ),
          const Divider(height: 24),
          _informationRow(
            'Bluetooth',
            _bluetoothConnected ? 'Demo Connected' : 'Disconnected',
            Icons.bluetooth,
          ),
          const Divider(height: 24),
          _informationRow(
            'Wi-Fi',
            _wifiConnected ? 'Demo Connected' : 'Disconnected',
            Icons.wifi,
          ),
        ],
      ),
    );
  }

  Widget _informationRow(
      String title,
      String value,
      IconData icon,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 21,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.body,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Communication status
  Widget _buildCommunicationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.primary,
              ),
              SizedBox(width: 9),
              Text(
                'Communication Status',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'The connection controls currently use demo states. '
                'Bluetooth scanning, Wi-Fi configuration, and ESP32 '
                'data communication will be integrated in the next steps.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

