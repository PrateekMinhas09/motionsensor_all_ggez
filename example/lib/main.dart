import 'package:flutter/material.dart';
import 'package:motionsensor_all_ggez/motionsensor_all_ggez.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext me) {
    return MaterialApp(
      title: 'Motion Sensors GGEZ',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MotionSensorHomeScreen(),
    );
  }
}

class MotionSensorHomeScreen extends StatefulWidget {
  const MotionSensorHomeScreen({super.key});

  @override
  State<MotionSensorHomeScreen> createState() => _MotionSensorHomeScreenState();
}

class _MotionSensorHomeScreenState extends State<MotionSensorHomeScreen> {
  MotionSensorBundle? _bundle;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final bundle = await MotionSensorAllGgez.getAllSensors();
      setState(() => _bundle = bundle);
    } catch (e) {
      debugPrint('Error fetching sensors: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    try {
      final bundle = await MotionSensorAllGgez.refreshSensors();
      setState(() => _bundle = bundle);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Motion sensors refreshed successfully!')),
        );
      }
    } catch (e) {
      debugPrint('Error refreshing sensors: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Motion Sensor All GGEZ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Sensors',
            onPressed: _isLoading ? null : _refreshData,
          ),
        ],
      ),
      body: _isLoading && _bundle == null
          ? const Center(child: CircularProgressIndicator())
          : _bundle == null
              ? const Center(child: Text('Failed to load motion sensors.'))
              : ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _buildSensorCard('Accelerometer', _bundle!.accelerometer),
                    _buildSensorCard('Gyroscope', _bundle!.gyroscope),
                    _buildSensorCard('Linear Acceleration', _bundle!.linearAcceleration),
                    _buildSensorCard('Gravity', _bundle!.gravity),
                    _buildSensorCard('Rotation Vector', _bundle!.rotationVector),
                    _buildSensorCard('Game Rotation Vector', _bundle!.gameRotationVector),
                    _buildSensorCard('Accelerometer (Uncalibrated)', _bundle!.accelerometerUncalibrated),
                    _buildSensorCard('Gyroscope (Uncalibrated)', _bundle!.gyroscopeUncalibrated),
                    _buildSensorCard('Significant Motion', _bundle!.significantMotion),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _refreshData,
        icon: const Icon(Icons.sync),
        label: const Text('Refresh All'),
      ),
    );
  }

  Widget _buildSensorCard(String title, MotionSensorInfo info) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(info.isAvailable ? 'Available' : 'Not Supported on Device',
            style: TextStyle(color: info.isAvailable ? Colors.green : Colors.red)),
        children: info.isAvailable
            ? [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Live Reading:', style: TextStyle(fontWeight: FontWeight.bold)),
                      if (info.reading != null) ...[
                        Text('X: ${info.reading!.x.toStringAsFixed(4)}'),
                        Text('Y: ${info.reading!.y.toStringAsFixed(4)}'),
                        Text('Z: ${info.reading!.z.toStringAsFixed(4)}'),
                        Text('Accuracy: ${info.reading!.accuracy}'),
                        Text('Timestamp: ${info.reading!.timestamp} ns'),
                      ] else
                        const Text('No live reading cached yet.'),
                      const Divider(),
                      const Text('Hardware Capabilities:', style: TextStyle(fontWeight: FontWeight.bold)),
                      if (info.capabilities != null) ...[
                        Text('Vendor: ${info.capabilities!.vendor}'),
                        Text('Name: ${info.capabilities!.name}'),
                        Text('Power: ${info.capabilities!.power} mA'),
                        Text('Resolution: ${info.capabilities!.resolution}'),
                        Text('Max Range: ${info.capabilities!.maximumRange}'),
                        Text('Min Delay: ${info.capabilities!.minDelay} µs'),
                        Text('Reporting Mode: ${info.capabilities!.reportingMode}'),
                      ]
                    ],
                  ),
                )
              ]
            : [],
      ),
    );
  }
}