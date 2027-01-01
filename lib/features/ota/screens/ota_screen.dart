
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../services/ota_service.dart';
import '../../../services/firmware_file_service.dart';

class OtaScreen extends StatefulWidget {
  const OtaScreen({super.key});

  @override
  State<OtaScreen> createState() => _OtaScreenState();
}

class _OtaScreenState extends State<OtaScreen> {
  final String _currentVersion = '1.0.0';
  final FirmwareFileService _fileService = FirmwareFileService();

  String _latestVersion = 'Not checked';
  String _releaseNotes = 'Check for the latest firmware.';

  bool _isChecking = false;
  bool _isSelecting = false;
  bool _updateAvailable = false;

  String? _errorMessage;
  PlatformFile? _selectedFirmware;
  int? _selectedFileSize;

  // Check Firebase for latest firmware.
  Future<void> _checkForUpdates() async {
    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    try {
      final firmware =
      await OtaService.instance.getLatestFirmware();

      if (!mounted) return;

      if (firmware == null) {
        setState(() {
          _latestVersion = 'Unavailable';
          _releaseNotes = 'No firmware information found.';
          _updateAvailable = false;
          _isChecking = false;
        });
        return;
      }

      final version = firmware['version']?.toString();
      final notes = firmware['releaseNotes']?.toString();

      if (version == null || version.isEmpty) {
        throw Exception('Firmware version is missing.');
      }

      setState(() {
        _latestVersion = version;
        _releaseNotes = notes ?? 'No release notes available.';
        _updateAvailable = version != _currentVersion;
        _isChecking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _updateAvailable
                ? 'New firmware version $version is available.'
                : 'Your firmware is up to date.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Could not check firmware: $e';
        _isChecking = false;
      });
    }
  }

  // Select and validate ESP32 firmware.
  Future<void> _selectFirmware() async {
    setState(() {
      _isSelecting = true;
      _errorMessage = null;
    });

    try {
      final file = await _fileService.pickFirmwareFile();

      if (!mounted) return;

      if (file == null) {
        setState(() {
          _isSelecting = false;
        });
        return;
      }

      final validationError =
      await _fileService.validateFirmwareFile(file);

      if (!mounted) return;

      if (validationError != null) {
        setState(() {
          _selectedFirmware = null;
          _selectedFileSize = null;
          _errorMessage = validationError;
          _isSelecting = false;
        });
        return;
      }

      // Get file size using the newer file_picker API.
      final fileSize = await file.length() ?? 0;

      if (!mounted) return;

      setState(() {
        _selectedFirmware = file;
        _selectedFileSize = fileSize;
        _isSelecting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Firmware file selected successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'File selection failed: $e';
        _isSelecting = false;
      });
    }
  }

  // Remove selected firmware.
  void _removeFirmware() {
    setState(() {
      _selectedFirmware = null;
      _selectedFileSize = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedFile = _selectedFirmware;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Firmware Updates'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // OTA Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.system_update_alt,
                    color: Colors.white,
                    size: 42,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Over-The-Air Updates',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Update your GreenPulse ESP32 firmware wirelessly.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Device Information
            const Text(
              'Device Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.memory,
              title: 'Device',
              value: 'ESP32 DevKit V1',
            ),

            _infoCard(
              icon: Icons.verified_outlined,
              title: 'Current Firmware',
              value: 'v$_currentVersion',
            ),

            _infoCard(
              icon: Icons.cloud_download_outlined,
              title: 'Latest Firmware',
              value: _latestVersion,
            ),

            const SizedBox(height: 20),

            // Firmware Status
            _sectionCard(
              title: 'Firmware Status',
              children: [
                _statusRow(
                  Icons.info_outline,
                  Colors.orange,
                  'ESP32 hardware connection is not configured yet.',
                ),
                const SizedBox(height: 16),
                const Text(
                  'Release Notes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(_releaseNotes),
              ],
            ),

            const SizedBox(height: 24),

            // Firmware File Selection
            const Text(
              'Firmware File Selection',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _sectionCard(
              title: 'Select ESP32 Firmware',
              children: [
                const Text(
                  'Choose your compiled ESP32 firmware (.bin) '
                      'file from your computer or device.',
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed:
                    _isSelecting ? null : _selectFirmware,
                    icon: _isSelecting
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.folder_open),
                    label: Text(
                      _isSelecting
                          ? 'Selecting...'
                          : 'Select Firmware (.bin)',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                if (selectedFile != null) ...[
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 10),

                  _statusRow(
                    Icons.check_circle,
                    Colors.green,
                    'Firmware file selected',
                  ),

                  const SizedBox(height: 12),

                  _fileDetail(
                    'File Name',
                    selectedFile.name,
                  ),

                  _fileDetail(
                    'File Size',
                    _fileService.formatFileSize(
                      _selectedFileSize ?? 0,
                    ),
                  ),

                  _fileDetail(
                    'File Type',
                    '.${selectedFile.extension ?? 'bin'}',
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: _removeFirmware,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove Selected File'),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 20),

            // Cloud Upload Status
            _sectionCard(
              title: 'Cloud Upload',
              children: [
                _statusRow(
                  Icons.cloud_off,
                  Colors.orange,
                  'Firebase Storage upload is currently unavailable.',
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your Firebase project currently uses the Spark '
                      'plan. Firebase Storage requires a billing-enabled '
                      'Blaze plan for this project.',
                ),
                const SizedBox(height: 12),
                const Text(
                  'The selected firmware file is only stored '
                      'locally. It has not been uploaded to Firebase '
                      'or installed on the ESP32.',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Check for Updates
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed:
                _isChecking ? null : _checkForUpdates,
                icon: _isChecking
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.refresh),
                label: Text(
                  _isChecking
                      ? 'Checking...'
                      : 'Check for Updates',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Center(
              child: Text(
                'Actual firmware installation will be enabled '
                    'after ESP32 hardware and OTA firmware setup.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.primary,
          size: 28,
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _statusRow(
      IconData icon,
      Color color,
      String message,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ],
    );
  }

  Widget _fileDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
