import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../calibration_store.dart';
import '../destinations_view_model.dart';
import '../flag_image.dart';
import 'destination_web_screen.dart';
import 'bucket_list_screen.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final viewModel = DestinationsViewModel();

  // Task 3: shake to surprise me
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const double _shakeThreshold = 8.0;
  DateTime _lastShake = DateTime(2000);
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    viewModel.load();
    _loadOffsets();
    // We REACT to the sensor (open a dialog), so we listen() ourselves...
    _shakeSub = accelerometerEventStream().listen(
      _onAccelerometer,
      onError: (e) => debugPrint('No accelerometer: $e'),
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel(); // ...and cancel() ourselves, before super.dispose()
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadOffsets() async {
    _offsets = await CalibrationStore.load();
  }

  void _onAccelerometer(AccelerometerEvent e) {
    final x = e.x - _offsets[0];
    final y = e.y - _offsets[1];
    final z = e.z - _offsets[2];
    final force = sqrt(x * x + y * y + z * z); // about 9.81 when still
    if ((force - 9.81).abs() <= _shakeThreshold) return; // not a shake

    final now = DateTime.now();
    if (now.difference(_lastShake) < const Duration(seconds: 1)) return;
    _lastShake = now;

    if (!mounted || _dialogOpen) return;
    if (ModalRoute.of(context)?.isCurrent != true) return; // screen on top?
    if (viewModel.destinations.isEmpty) return;

    _showSurprise();
  }

  Future<void> _showSurprise() async {
    final list = viewModel.destinations;
    final d = list[Random().nextInt(list.length)];
    _dialogOpen = true;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Surprise!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FlagImage(url: d.flagUrl, width: 80),
            const SizedBox(height: 12),
            Text(d.name, style: const TextStyle(fontSize: 20)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Shake again'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!viewModel.favoriteNames.contains(d.name)) {
                viewModel.toggleFavorite(d.name); // Lab 4
              }
              Navigator.pop(context);
            },
            child: const Text('Save to Bucket List'),
          ),
        ],
      ),
    );
    _dialogOpen = false; // after the dialog closes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
              _loadOffsets(); // they may have recalibrated
            },
          ),
          IconButton(
            icon: const Icon(Icons.groups),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BuddiesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BucketListScreen(
                    savedDestinations: viewModel.destinations
                        .where((d) => viewModel.favoriteNames.contains(d.name))
                        .toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, child) {
            if (viewModel.destinations.isNotEmpty) {
              return ListView.builder(
                itemCount: viewModel.destinations.length,
                itemBuilder: (context, index) {
                  final d = viewModel.destinations[index];
                  final isFav = viewModel.favoriteNames.contains(d.name);
                  return Card(
                    child: ListTile(
                      leading: FlagImage(url: d.flagUrl),
                      title: Text(d.name),
                      subtitle:
                          Text('${d.capital} · ${d.region} · ${d.population}'),
                      trailing: IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.deepOrange : Colors.grey,
                        ),
                        onPressed: () => viewModel.toggleFavorite(d.name),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DestinationWebScreen(name: d.name),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            } else if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return Center(
                child: Text(viewModel.error ?? 'No destinations'),
              );
            }
          },
        ),
      ),
    );
  }
}
