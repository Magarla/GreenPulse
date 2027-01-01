
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class GardenDatabaseService {
  static final GardenDatabaseService instance =
  GardenDatabaseService._internal();

  GardenDatabaseService._internal();

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    'https://greenpulse-90f57-default-rtdb.firebaseio.com',
  );

  DatabaseReference get _root => _database.ref('GreenPulse');

  // Read sensor, motor and irrigation data
  Stream<DatabaseEvent> getGardenData() {
    return _root.onValue;
  }

  // Send motor ON/OFF command
  Future<void> updateMotorCommand(bool isOn) async {
    await _root.child('motor').update({
      'command': isOn ? 'ON' : 'OFF',
    });
  }

  // Update irrigation mode
  Future<void> updateIrrigationMode(String mode) async {
    await _root.child('irrigation').update({
      'mode': mode,
    });
  }

  // Update soil moisture threshold
  Future<void> updateThreshold(int threshold) async {
    await _root.child('irrigation').update({
      'threshold': threshold,
    });
  }

  // Save watering duration
  Future<void> updateWateringDuration(int duration) async {
    await _root.child('irrigation').update({
      'wateringDuration': duration,
    });
  }
}
