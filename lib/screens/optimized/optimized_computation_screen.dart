import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:isolate';
import '../../widgets/rebuild_stats_overlay.dart';

/// Optimized screen with Async and Isolate solutions
/// Demonstrates two ways to keep the UI responsive during heavy computation
class OptimizedComputationScreen extends StatefulWidget {
  const OptimizedComputationScreen({super.key});

  @override
  State<OptimizedComputationScreen> createState() =>
      _OptimizedComputationScreenState();
}

class _OptimizedComputationScreenState extends State<OptimizedComputationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _logoController;
  String _asyncResult = 'Click "Async" to compute';
  String _isolateResult = 'Click "Isolate" to compute';
  bool _isComputingAsync = false;
  bool _isComputingIsolate = false;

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

  /// ✅ Solution 1: Use async/await (good for I/O, less CPU intensive)
  Future<void> _performAsyncComputation() async {
    setState(() {
      _isComputingAsync = true;
      _asyncResult = 'Computing (Async)... Logo stays smooth!';
    });

    // Break computation into chunks to allow UI updates
    final result = await _heavyComputationAsync();

    setState(() {
      _isComputingAsync = false;
      _asyncResult = 'Result: $result\n(Logo stayed smooth with async!)';
    });
  }

  /// ✅ Solution 2: Use Isolate (best for heavy CPU work)
  Future<void> _performIsolateComputation() async {
    setState(() {
      _isComputingIsolate = true;
      _isolateResult = 'Computing (Isolate)... Logo is super smooth!';
    });

    try {
      // Run computation in a separate isolate (separate thread)
      final result = await Isolate.run(_heavyComputationIsolate);

      setState(() {
        _isComputingIsolate = false;
        _isolateResult =
            'Result: $result\n(Isolate - truly background processing!)';
      });
    } catch (e) {
      setState(() {
        _isComputingIsolate = false;
        _isolateResult = 'Error: $e';
      });
    }
  }

  /// Async computation with chunks to allow UI updates
  Future<int> _heavyComputationAsync() async {
    int result = 0;
    const chunkSize = 10000000;
    const chunks = 10;

    for (int chunk = 0; chunk < chunks; chunk++) {
      // Do computation in this chunk
      for (int i = 0; i < chunkSize; i++) {
        result += i % 10;
      }
      // Yield control back to UI (allow frame rendering)
      await Future.delayed(const Duration(milliseconds: 1));
    }

    return result;
  }

  /// Computation for isolate (runs in separate thread)
  static int _heavyComputationIsolate() {
    int result = 0;
    // Same heavy computation, but doesn't block UI thread
    for (int i = 0; i < 100000000; i++) {
      result += i % 10;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Optimized Computation'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Solution card
                Card(
                  margin: const EdgeInsets.all(16),
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'UI Thread Responsive',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Two solutions: Async + Isolate\nLogo keeps spinning, no freezing!',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green[900],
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
                Center(
                  child: AnimatedBuilder(
                    animation: _logoController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _logoController.value * 2 * math.pi,
                        child: Icon(
                          Icons.flutter_dash,
                          size: 120,
                          color: Colors.green[600],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30),
                // Async solution
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '1',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[700],
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Async/Await Solution',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Break work into chunks, yield control\nGood for I/O operations',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isComputingAsync
                              ? null
                              : _performAsyncComputation,
                          icon: const Icon(Icons.speed),
                          label: const Text('Start Async Computation'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[600],
                            disabledBackgroundColor: Colors.blue[300],
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _asyncResult,
                          style: TextStyle(
                            fontSize: 14,
                            color: _isComputingAsync
                                ? Colors.blue[700]
                                : Colors.grey[700],
                            fontWeight: _isComputingAsync
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Isolate solution
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.purple[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '2',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple[700],
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Isolate Solution',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.purple[700],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Run on separate thread/isolate\nBest for heavy CPU computations',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isComputingIsolate
                              ? null
                              : _performIsolateComputation,
                          icon: const Icon(Icons.workspaces),
                          label: const Text('Start Isolate Computation'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple[600],
                            disabledBackgroundColor: Colors.purple[300],
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isolateResult,
                          style: TextStyle(
                            fontSize: 14,
                            color: _isComputingIsolate
                                ? Colors.purple[700]
                                : Colors.grey[700],
                            fontWeight: _isComputingIsolate
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Comparison table
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.grey[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Comparison',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        const _ComparisonRow(
                            'UI Responsive', '❌ No', '✅ Somewhat', '✅✅ Yes'),
                        const _ComparisonRow(
                            'For I/O Work', '-', '✅ Good', '⚠️ Overkill'),
                        const _ComparisonRow(
                            'For CPU Work', '-', '⚠️ Decent', '✅ Best'),
                        const _ComparisonRow(
                            'Complexity', '-', '🟢 Simple', '🟡 Moderate'),
                        const _ComparisonRow('Overhead', '-', 'Low', 'Medium'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
          const RebuildStatsOverlay(),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  final String label;
  final String blocking;
  final String async;
  final String isolate;

  const _ComparisonRow(this.label, this.blocking, this.async, this.isolate);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(async, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text(isolate, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
