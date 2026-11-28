import 'package:shared_preferences/shared_preferences.dart';

// Saves the three accelerometer offsets (this phone's error) on the disk.
class CalibrationStore {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static Future<void> save(List<double> offsets) async {
    await _prefs.setDouble('offset_x', offsets[0]);
    await _prefs.setDouble('offset_y', offsets[1]);
    await _prefs.setDouble('offset_z', offsets[2]);
  }

  // Never calibrated → zeros (no correction)
  static Future<List<double>> load() async {
    return [
      await _prefs.getDouble('offset_x') ?? 0.0,
      await _prefs.getDouble('offset_y') ?? 0.0,
      await _prefs.getDouble('offset_z') ?? 0.0,
    ];
  }
}
