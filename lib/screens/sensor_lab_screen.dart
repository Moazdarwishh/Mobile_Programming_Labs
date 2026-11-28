import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

// Task 1: only DISPLAYS values, so StreamBuilder is enough —
// it subscribes when shown and cancels when the screen is gone.
class SensorLabScreen extends StatelessWidget {
  const SensorLabScreen({super.key});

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
                stream: accelerometerEventStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text('Waiting for accelerometer data...');
                  }
                  final a = snapshot.data!;
                  return Text(
                    'X: ${a.x.toStringAsFixed(2)}   '
                    'Y: ${a.y.toStringAsFixed(2)}   '
                    'Z: ${a.z.toStringAsFixed(2)}',
                  );
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Gyroscope (rad/s)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              StreamBuilder<GyroscopeEvent>(
                stream: gyroscopeEventStream(),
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
            ],
          ),
        ),
      ),
    );
  }
}
