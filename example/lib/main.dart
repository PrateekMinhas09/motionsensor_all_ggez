import 'package:flutter/material.dart';
import 'package:motionsensor_all_ggez/motionsensor_all_ggez.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motion Sensors GGEZ',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    setState(() => _isLoading = true);
    await MotionSensorAllGgez.refreshSensors();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Motion Sensors'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshAll,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Accessing properties across separate classes directly via MotionSensorAllGgez:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Expanded(child: FirstPageWidget()),
                  const Divider(),
                  const Expanded(child: SecondPageWidget()),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _refreshAll,
        icon: const Icon(Icons.sync),
        label: const Text('Refresh All Sensors'),
      ),
    );
  }
}

/// Separate Widget/Page #1 - Reads Accelerometer directly
class FirstPageWidget extends StatelessWidget {
  const FirstPageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.purple.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Class 1: Accelerometer Page', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text('Vendor: ${MotionSensorAllGgez.accelerometer.vendor}'),
            Text('X Axis: ${MotionSensorAllGgez.accelerometer.x}'),
            Text('Y Axis: ${MotionSensorAllGgez.accelerometer.y}'),
            Text('Z Axis: ${MotionSensorAllGgez.accelerometer.z}'),
            Text('Power: ${MotionSensorAllGgez.accelerometer.power} mA'),
          ],
        ),
      ),
    );
  }
}

/// Separate Widget/Page #2 - Reads Gyroscope & Gravity directly
class SecondPageWidget extends StatelessWidget {
  const SecondPageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Class 2: Gyroscope & Gravity Page', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text('Gyroscope Vendor: ${MotionSensorAllGgez.gyroscope.vendor}'),
            Text('Gyroscope Speed X: ${MotionSensorAllGgez.gyroscope.x} rad/s'),
            Text('Gravity Force Y: ${MotionSensorAllGgez.gravity.y} m/s²'),
            Text('Linear Accel Z: ${MotionSensorAllGgez.linearAcceleration.z} m/s²'),
          ],
        ),
      ),
    );
  }
}