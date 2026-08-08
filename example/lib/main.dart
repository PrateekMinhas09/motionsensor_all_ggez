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
      title: 'Realtime Motion Sensors GGEZ',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const LiveSensorScreen(),
    );
  }
}

class LiveSensorScreen extends StatefulWidget {
  const LiveSensorScreen({super.key});

  @override
  State<LiveSensorScreen> createState() => _LiveSensorScreenState();
}

class _LiveSensorScreenState extends State<LiveSensorScreen> {
  @override
  void initState() {
    super.initState();
    // Start continuous 0.1s updates
    MotionSensorAllGgez.startLiveUpdates();
  }

  @override
  void dispose() {
    // Stop stream when leaving screen to save battery
    MotionSensorAllGgez.stopLiveUpdates();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Motion Sensors (0.1s Updates)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Efficient Widget #1 - Rebuilds ONLY when new data arrives
            const AccelerometerDisplay(),
            const SizedBox(height: 16),
            // Efficient Widget #2 - Rebuilds ONLY when new data arrives
            const GyroscopeDisplay(),
          ],
        ),
      ),
    );
  }
}

/// Display Widget 1: Accesses MotionSensorAllGgez.accelerometer without setState
class AccelerometerDisplay extends StatelessWidget {
  const AccelerometerDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MotionSensorBundle>(
      valueListenable: MotionSensorAllGgez.notifier,
      builder: (context, bundle, child) {
        // Direct static calls work cleanly inside the listener builder
        final accel = MotionSensorAllGgez.accelerometer;
        return Card(
          color: Colors.deepPurple.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Accelerometer (Live 10Hz)', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('X: ${accel.x.toStringAsFixed(3)} m/s²'),
                Text('Y: ${accel.y.toStringAsFixed(3)} m/s²'),
                Text('Z: ${accel.z.toStringAsFixed(3)} m/s²'),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Display Widget 2: Accesses MotionSensorAllGgez.gyroscope without setState
class GyroscopeDisplay extends StatelessWidget {
  const GyroscopeDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MotionSensorBundle>(
      valueListenable: MotionSensorAllGgez.notifier,
      builder: (context, bundle, child) {
        final gyro = MotionSensorAllGgez.gyroscope;
        return Card(
          color: Colors.blue.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gyroscope (Live 10Hz)', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('X: ${gyro.x.toStringAsFixed(3)} rad/s'),
                Text('Y: ${gyro.y.toStringAsFixed(3)} rad/s'),
                Text('Z: ${gyro.z.toStringAsFixed(3)} rad/s'),
              ],
            ),
          ),
        );
      },
    );
  }
}