import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ManualGrowImage());
  }
}

class ManualGrowImage extends StatefulWidget {
  const ManualGrowImage({super.key});

  @override
  State<ManualGrowImage> createState() => _ManualGrowImageState();
}

class _ManualGrowImageState extends State<ManualGrowImage> {
  static const double smallSize = 100.0;
  static const double bigSize = 200.0;

  static const Duration animDuration = Duration(seconds: 2);

  double currentSize = smallSize; // start small
  Timer? _timer;
  bool animating = false;

  // animation
  double _easeInOut(double t) => 0.5 - 0.5 * math.cos(math.pi * t);

  void _animate(double from, double to, VoidCallback onDone) {
    _timer?.cancel();
    animating = true;
    final startTime = DateTime.now();

    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      double t = elapsed / animDuration.inMilliseconds;
      if (t >= 1.0) t = 1.0;

      final eased = _easeInOut(t);
      setState(() {
        currentSize = from + (to - from) * eased;
      });

      if (t >= 1.0) {
        timer.cancel();
        animating = false;
        onDone();
      }
    });
  }

  void _onTap() {
    if (animating) return;
    _animate(smallSize, bigSize, () {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _animate(bigSize, smallSize, () {});
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/court.jpg', fit: BoxFit.cover),
          ),

          Center(
            child: GestureDetector(
              onTap: _onTap,
              child: Image.asset(
                'assets/bball.webp',
                width: currentSize,
                height: currentSize,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
