import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../services/performance_monitor_service.dart';
import '../../widgets/performance_metrics_panel.dart';
import '../../widgets/rebuild_stats_overlay.dart';
import '../../widgets/optimization_info_card.dart';
import '../../models/animation_item.dart';

/// Non-optimized animation screen demonstrating SEVERE JANK issues
/// This screen intentionally demonstrates ALL jank-causing scenarios:
///
/// 1. CPU/Main Thread Blocking (>16ms frame time)
///    - Heavy recursive Fibonacci calculations on UI thread (10-15ms)
///    - Complex trigonometric computations per frame (5-8ms)
///    - String allocations causing GC pressure
///
/// 2. Deep View Hierarchy (7+ levels)
///    - Nested Stack → Container → Column → Row → Container → ClipRect → Image
///    - Forces multiple measure/layout passes
///
/// 3. Remeasurement Loops
///    - IntrinsicHeight/Width causing 2-3x measurement
///    - Nested flexible widgets
///
/// 4. Overdraw Issues (3-4x pixel painting)
///    - Multiple opaque background layers
///    - No RepaintBoundary isolation
///    - Entire screen redraws on each animation frame
///
/// 5. No Caching/Optimization
///    - Synchronous image decoding blocks UI
///    - Gradient shader recalculated every frame
///    - No const constructors
///
/// Expected Result: 25-45 FPS with frequent frame drops > 16.67ms
/// Frame time: 20-40ms (target: <16.67ms)
class JankyAnimationScreen extends StatefulWidget {
  const JankyAnimationScreen({super.key});

  @override
  State<JankyAnimationScreen> createState() => _JankyAnimationScreenState();
}

class _JankyAnimationScreenState extends State<JankyAnimationScreen>
    with TickerProviderStateMixin {
  final _performanceMonitor = PerformanceMonitorService();
  bool _showMetrics = true;

  // ❌ BAD: 50 separate animation controllers (memory overhead ~5MB)
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  final List<AnimationItem> _items = List.generate(
    50,
    (index) => AnimationItem(
      id: index,
      title: 'Janky Item #$index',
      imageUrl: 'https://picsum.photos/200/200?random=$index',
      progress: 0.0,
    ),
  );

  // ❌ BAD: Simulate GC pressure with unnecessary allocations
  final List<String> _gcPressure = [];
  int _frameCount = 0;

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Janky Animation (Non-Optimized)');
    _initAnimations();
  }

  void _initAnimations() {
    // ❌ BAD: 50 controllers = 50x memory + CPU overhead
    _controllers = List.generate(
      _items.length,
      (index) => AnimationController(
        duration: const Duration(seconds: 2),
        vsync: this,
      )..repeat(reverse: true),
    );

    _animations = _controllers
        .map((controller) => Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: controller,
                curve: Curves.easeInOut,
              ),
            ))
        .toList();
  }

  @override
  void dispose() {
    _performanceMonitor.stopMonitoring();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ❌ BAD: Create garbage to trigger GC pauses every ~100 frames
    _frameCount++;
    if (_frameCount % 5 == 0) {
      _gcPressure.add('Frame $_frameCount - ${DateTime.now()}');
      if (_gcPressure.length > 100) {
        _gcPressure.clear(); // Trigger GC
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('❌ Janky Animation (20-40 FPS)'),
        actions: [
          IconButton(
            icon: Icon(_showMetrics ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _showMetrics = !_showMetrics),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              if (_showMetrics)
                const PerformanceMetricsPanel(
                  screenName: 'Animation (Non-Optimized)',
                ),
              const OptimizationInfoCard(
                title: '❌ Severe Jank Causes',
                features: [
                  '🔴 Heavy CPU work on UI thread (Fibonacci)',
                  '🔴 Deep view hierarchy (7+ levels)',
                  '🔴 Multiple measure passes (IntrinsicHeight)',
                  '🔴 Overdraw (3-4x pixel repainting)',
                  '🔴 No RepaintBoundary isolation',
                  '🔴 50 animation controllers overhead',
                  '🔴 GC pressure from allocations',
                ],
                backgroundColor: Color(0xFFFFEBEE),
                iconColor: Colors.red,
                textColor: Colors.black87,
                icon: Icons.warning_amber,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    // ❌ BAD: Entire card rebuilds on every frame
                    return AnimatedBuilder(
                      animation: _animations[index],
                      builder: (context, child) {
                        final staggeredValue =
                            ((_animations[index].value + index * 0.1) % 1.0);
                        return _buildSeverelyJankyItem(
                          _items[index],
                          staggeredValue,
                          index,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          const RebuildStatsOverlay(),
        ],
      ),
    );
  }

  Widget _buildSeverelyJankyItem(
      AnimationItem item, double animationValue, int index) {
    // ❌ BAD #1: HEAVY CPU BLOCKING - Recursive Fibonacci (takes 10-15ms!)
    final fibValue = _calculateFibonacci(25 + (index % 5)); // Varies by item

    // ❌ BAD #2: HEAVY TRIGONOMETRIC CALCULATIONS (takes 5-8ms!)
    final expensiveValue = _performHeavyCalculations(animationValue, fibValue);

    // ❌ BAD #3: STRING ALLOCATIONS (GC pressure) - kept for debugging
    // ignore: unused_local_variable
    final timestamp = DateTime.now().toString();
    // ignore: unused_local_variable
    final debugInfo = 'Frame: $_frameCount, Fib: $fibValue, Time: $timestamp';

    // ❌ BAD #4: DEEP VIEW HIERARCHY (7+ levels of nesting)
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 4,
      child: Stack(
        // Level 1
        children: [
          // ❌ BAD #5: OVERDRAW - Multiple opaque background layers
          Container(
            // Level 2 - Background layer 1
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              gradient: LinearGradient(
                // ❌ Recalculated every frame!
                colors: [
                  Colors.grey.shade200,
                  Colors.grey.shade100,
                ],
              ),
            ),
          ),
          Container(
            // Level 3 - Background layer 2 (OVERDRAW!)
            height: 180,
            color: Colors.white.withOpacity(0.9),
          ),
          // Actual content with deep nesting
          Container(
            // Level 4
            height: 180,
            padding: const EdgeInsets.all(12),
            child: IntrinsicHeight(
              // ❌ BAD #6: Forces remeasurement!
              child: Row(
                // Level 5
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ❌ BAD #7: DEEP IMAGE NESTING + OVERDRAW
                  _buildDeeplyNestedImage(item.imageUrl, animationValue),
                  const SizedBox(width: 16),
                  // ❌ BAD #8: NESTED FLEXIBLE WIDGETS
                  Expanded(
                    child: IntrinsicHeight(
                      // ❌ Another remeasurement!
                      child: Column(
                        // Level 6
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Title with shadow (expensive)
                          Container(
                            // Level 7
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // ❌ BAD #9: EXPENSIVE CUSTOM PAINT (no caching)
                          _buildExpensiveProgressBar(expensiveValue),
                          const SizedBox(height: 8),
                          // ❌ BAD #10: STRING FORMATTING EVERY FRAME
                          Text(
                            'Progress: ${(expensiveValue * 100).toStringAsFixed(0)}%\n'
                            'Fib(${{25 + (index % 5)}}): $fibValue\n'
                            'Calc: ${expensiveValue.toStringAsFixed(3)}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // ❌ BAD #11: ANIMATED ROTATION (no isolation)
                  Transform.rotate(
                    angle: animationValue * 2 * math.pi,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          // ❌ Recalculated!
                          colors: [
                            Colors.blue.withOpacity(animationValue),
                            Colors.blue.withOpacity(animationValue * 0.5),
                          ],
                        ),
                      ),
                      child: Icon(
                        Icons.refresh,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ❌ BAD: DEEP IMAGE NESTING (6+ levels)
  Widget _buildDeeplyNestedImage(String imageUrl, double animationValue) {
    return Stack(
      // Level 6
      children: [
        Container(
          // Level 7 - Background
          width: 100,
          height: 140,
          color: Colors.grey[300],
        ),
        Container(
          // Level 8 - Shadow layer (OVERDRAW!)
          width: 100,
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3 * animationValue),
                blurRadius: 20, // ❌ Expensive blur!
                spreadRadius: 5,
              ),
            ],
          ),
        ),
        Container(
          // Level 9 - Image container
          width: 100,
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              // ❌ OVERDRAW + gradient!
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.3),
              ],
            ),
          ),
          child: ClipRRect(
            // Level 10
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              // Level 11
              children: [
                Image.network(
                  imageUrl,
                  width: 100,
                  height: 140,
                  fit: BoxFit.cover,
                  // ❌ BAD: No caching, synchronous decode blocks UI!
                  cacheWidth: null,
                  cacheHeight: null,
                ),
                // ❌ OVERDRAW: Another gradient on top!
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.blue.withOpacity(0.2 * animationValue),
                        Colors.purple.withOpacity(0.2 * animationValue),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ❌ BAD: EXPENSIVE PROGRESS BAR (always repaints)
  Widget _buildExpensiveProgressBar(double progress) {
    return Container(
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _VeryExpensiveProgressPainter(
          progress: progress,
          color: Colors.blue,
        ),
      ),
    );
  }

  // ❌ BAD #1: RECURSIVE FIBONACCI - BLOCKS UI THREAD (10-15ms!)
  int _calculateFibonacci(int n) {
    if (n <= 1) return n;
    // Intentionally inefficient recursive calculation
    return _calculateFibonacci(n - 1) + _calculateFibonacci(n - 2);
  }

  // ❌ BAD #2: HEAVY CALCULATIONS - BLOCKS UI THREAD (5-8ms!)
  double _performHeavyCalculations(double value, int fibValue) {
    var result = value;

    // Complex trigonometric operations
    for (var i = 0; i < 2000; i++) {
      result =
          math.sin(result * math.pi) * math.cos(fibValue.toDouble()) * 0.5 +
              0.5;
      result = math.sqrt(result.abs()) * math.tan(result) * 0.5 + 0.5;
    }

    // More allocations (GC pressure)
    final list = List.generate(50, (i) => result * i);
    result = list.reduce((a, b) => a + b) / list.length;

    return result.clamp(0.0, 1.0);
  }
}

/// ❌ VERY EXPENSIVE CUSTOM PAINTER
/// - Multiple gradients
/// - Complex paths
/// - Always returns true in shouldRepaint
class _VeryExpensiveProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _VeryExpensiveProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ❌ BAD: MULTIPLE LAYERS (OVERDRAW!)

    // Layer 1: Background with gradient
    final backgroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.grey[300]!, Colors.grey[400]!],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(12),
      ),
      backgroundPaint,
    );

    // Layer 2: Shadow (OVERDRAW!)
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 2, size.width * progress - 2, size.height - 2),
        const Radius.circular(10),
      ),
      shadowPaint,
    );

    // Layer 3: Progress with complex gradient
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color,
          color.withOpacity(0.7),
          color.withOpacity(0.5),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width * progress, size.height),
      );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * progress, size.height),
        const Radius.circular(12),
      ),
      progressPaint,
    );

    // Layer 4: Shine effect (MORE OVERDRAW!)
    final shinePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.3),
          Colors.transparent,
          Colors.black.withOpacity(0.1),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width * progress, size.height),
      );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * progress, size.height),
        const Radius.circular(12),
      ),
      shinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VeryExpensiveProgressPainter oldDelegate) {
    // ❌ BAD: ALWAYS REPAINTS (even when nothing changed!)
    return true;
  }
}
