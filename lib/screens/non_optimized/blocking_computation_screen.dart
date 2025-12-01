import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../widgets/rebuild_stats_overlay.dart';

/// Non-optimized screen that blocks UI during heavy computation
/// The Flutter logo will FREEZE while computing
class BlockingComputationScreen extends StatefulWidget {
  const BlockingComputationScreen({super.key});

  @override
  State<BlockingComputationScreen> createState() =>
      _BlockingComputationScreenState();
}

class _BlockingComputationScreenState extends State<BlockingComputationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _logoController;
  String _result = 'Click button to compute';
  bool _isComputing = false;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  void _performBlockingComputation() {
    setState(() {
      _isComputing = true;
      _result = 'Computing... Logo will FREEZE';
    });

    // ❌ BAD: Heavy computation blocks the main thread
    // The logo animation will stop because the thread is blocked
    final result = _heavyComputation();

    setState(() {
      _isComputing = false;
      _result = 'Result: $result\n(Logo was frozen during computation)';
    });
  }

  /// Simulate heavy computation (blocking)
  int _heavyComputation() {
    int result = 0;
    // Fibonacci calculation - very expensive
    for (int i = 0; i < 100000000; i++) {
      result += i % 10;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('❌ Blocking Computation'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Problem card
              Card(
                margin: const EdgeInsets.all(16),
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning, color: Colors.red[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Main Thread Blocked',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red[700],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Heavy computation blocks the entire UI\nLogo freezes, app becomes unresponsive',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red[900],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Animated logo
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Spinning Flutter logo
                      AnimatedBuilder(
                        animation: _logoController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _logoController.value * 2 * math.pi,
                            child: Icon(
                              Icons.flutter_dash,
                              size: 120,
                              color: Colors.blue[600],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 40),
                      // Status text
                      Text(
                        _result,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: _isComputing ? Colors.red : Colors.grey[700],
                          fontWeight: _isComputing
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Heavy computation button
                      ElevatedButton.icon(
                        onPressed:
                            _isComputing ? null : _performBlockingComputation,
                        icon: const Icon(Icons.calculate),
                        label: const Text('Start Heavy Computation'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[600],
                          disabledBackgroundColor: Colors.red[300],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Watch the logo freeze!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const RebuildStatsOverlay(),
        ],
      ),
    );
  }
}
