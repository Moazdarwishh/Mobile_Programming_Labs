import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../calibration_store.dart';

// Displays live readings with StreamBuilder (it subscribes and cancels
// for us). Stateful now, so the accelerometer stream is created ONCE.
class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> offsets = [0, 0, 0];
  late final Stream<AccelerometerEvent> _accel;
  late final Stream<GyroscopeEvent> _gyro;
  bool _calibrating = false;

  @override
  void initState() {
    super.initState();
    _accel = accelerometerEventStream(); // once, not in build()
    _gyro = gyroscopeEventStream();
    _loadOffsets();
  }

  Future<void> _loadOffsets() async {
    final saved = await CalibrationStore.load();
    if (!mounted) return;
    setState(() => offsets = saved);
  }

  Future<void> _calibrate() async {
    setState(() => _calibrating = true); // button off
    try {
      final samples = await _accel
          .take(50)
          .timeout(const Duration(seconds: 5))
          .toList();

      // average each axis
      double sx = 0, sy = 0, sz = 0;
      for (final e in samples) {
        sx += e.x;
        sy += e.y;
        sz += e.z;
      }
      final n = samples.length;
      final newOffsets = [sx / n - 0, sy / n - 0, sz / n - 9.81];

      await CalibrationStore.save(newOffsets);
      if (!mounted) return;
      setState(() => offsets = newOffsets);
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No sensor data. Calibration cancelled.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _calibrating = false); // button on
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Accelerometer (m/s²)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              StreamBuilder<AccelerometerEvent>(
                stream: _accel, // not a new stream
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text('Waiting for accelerometer data...');
                  }
                  final a = snapshot.data!;
                  return Text(
                    'X: ${(a.x - offsets[0]).toStringAsFixed(2)}   '
                    'Y: ${(a.y - offsets[1]).toStringAsFixed(2)}   '
                    'Z: ${(a.z - offsets[2]).toStringAsFixed(2)}',
                  );
                },
              ),
              Text(
                'Offsets: ${offsets[0].toStringAsFixed(2)}, '
                '${offsets[1].toStringAsFixed(2)}, '
                '${offsets[2].toStringAsFixed(2)}',
              ),
              const SizedBox(height: 24),
              const Text(
                'Gyroscope (rad/s)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              StreamBuilder<GyroscopeEvent>(
                stream: _gyro,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text('Waiting for gyroscope data...');
                  }
                  final g = snapshot.data!;
                  return Text(
                    'X: ${g.x.toStringAsFixed(2)}   '
                    'Y: ${g.y.toStringAsFixed(2)}   '
                    'Z: ${g.z.toStringAsFixed(2)}',
                  );
                },
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: _calibrating ? null : _calibrate,
                  child: Text(
                    _calibrating ? 'Calibrating...' : 'Calibrate Sensors',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
