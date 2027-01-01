
import 'package:file_picker/file_picker.dart';

class FirmwareFileService {
  // Select one ESP32 firmware file.
  Future<PlatformFile?> pickFirmwareFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['bin'],
    );

    return file;
  }

  // Validate selected firmware.
  Future<String?> validateFirmwareFile(PlatformFile file) async {
    if (file.extension?.toLowerCase() != 'bin') {
      return 'Please select a .bin firmware file.';
    }

    final fileSize = await file.length();

    if (fileSize == null) {
      return 'Unable to determine firmware file size.';
    }

    if (fileSize <= 0) {
      return 'The firmware file is empty.';
    }

    return null;
  }

  // Format file size.
  String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
