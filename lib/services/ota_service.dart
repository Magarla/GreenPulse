
import 'package:firebase_database/firebase_database.dart';

class OtaService {
  OtaService._();

  static final OtaService instance = OtaService._();

  final DatabaseReference _firmwareRef =
  FirebaseDatabase.instance.ref('GreenPulse/firmware');

  // Listen for firmware information from Firebase.
  Stream<DatabaseEvent> getFirmwareInfo() {
    return _firmwareRef.onValue;
  }

  // Fetch the latest firmware information.
  Future<Map<String, dynamic>?> getLatestFirmware() async {
    try {
      final snapshot = await _firmwareRef.get();

      if (!snapshot.exists || snapshot.value is! Map) {
        return null;
      }

      final firmwareData =
      Map<String, dynamic>.from(snapshot.value as Map);

      return firmwareData;
    } catch (e) {
      throw Exception('Failed to fetch firmware information: $e');
    }
  }

  // Read the latest firmware version.
  Future<String?> getLatestVersion() async {
    final firmwareData = await getLatestFirmware();

    return firmwareData?['version']?.toString();
  }

  // Read firmware release notes.
  Future<String?> getReleaseNotes() async {
    final firmwareData = await getLatestFirmware();

    return firmwareData?['releaseNotes']?.toString();
  }
}
