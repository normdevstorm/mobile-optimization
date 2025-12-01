import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../services/performance_monitor_service.dart';
import '../../services/computation_isolate_service.dart';
import '../../widgets/performance_metrics_panel.dart';
import '../../widgets/rebuild_stats_overlay.dart';
import '../../widgets/optimization_info_card.dart';
import '../../models/animation_item.dart';

/// Optimized animation screen using Isolates for heavy computations
/// Solutions applied:
/// 1. Isolates for background computation (no UI blocking)
/// 2. RepaintBoundary for isolated repaints
/// 3. Cached images with proper sizing
/// 4. Efficient custom painters
/// 5. Single animation controller
class IsolateOptimizedAnimationScreen extends StatefulWidget {
  const IsolateOptimizedAnimationScreen({super.key});

  @override
  State<IsolateOptimizedAnimationScreen> createState() =>
      _IsolateOptimizedAnimationScreenState();
}

class _IsolateOptimizedAnimationScreenState
    extends State<IsolateOptimizedAnimationScreen>
    with TickerProviderStateMixin {
  final _performanceMonitor = PerformanceMonitorService();
  final _computationService = ComputationIsolateService();
  bool _showMetrics = true;

  late AnimationController _masterController;
  late Animation<double> _masterAnimation;

  // Cache for computed values
  final Map<int, double> _computedValues = {};

  final List<AnimationItem> _items = List.generate(
    50,
    (index) => AnimationItem(
      id: index,
      title: 'Computed Item #$index',
      imageUrl: 'https://picsum.photos/200/200?random=$index',
      progress: 0.0,
    ),
  );

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Isolate Animation (Optimized)');
    _initAnimation();
    _initIsolate();
  }

  Future<void> _initIsolate() async {
    await _computationService.initialize();
  }

  void _initAnimation() {
    _masterController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _masterAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: Curves.easeInOut,
      ),
    );

    // Listen to animation and compute in background
    _masterController.addListener(_onAnimationUpdate);
  }

  void _onAnimationUpdate() {
    // Compute heavy values in isolate for visible items
    // Only compute every 5 frames to reduce overhead
    if (_masterController.value % 0.1 < 0.02) {
      for (int i = 0; i < math.min(10, _items.length); i++) {
        final id = 'item_$i';
        final staggeredValue = ((_masterAnimation.value + i * 0.1) % 1.0);

        // ✅ GOOD: Compute in isolate (non-blocking)
        _computationService.computeAsync(id, staggeredValue).then((result) {
          if (mounted) {
            setState(() {
              _computedValues[i] = result;
            });
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _performanceMonitor.stopMonitoring();
    _masterController.removeListener(_onAnimationUpdate);
    _masterController.dispose();
    _computationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Isolate Computation'),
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
                  screenName: 'Animation (Isolate Optimized)',
                ),
              const OptimizationInfoCard(
                title: '✅ Isolate Optimization',
                features: [
                  'Isolates for background computation',
                  'No UI thread blocking',
                  'RepaintBoundary isolation',
                  'Cached computation results',
                  'Single animation controller',
                  'Smooth 60 FPS despite heavy work',
                ],
                backgroundColor: Color(0xFFE8F5E9),
                iconColor: Colors.green,
                textColor: Colors.black87,
                icon: Icons.check_circle,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    return RepaintBoundary(
                      child: _IsolateOptimizedItem(
                        item: _items[index],
                        animation: _masterAnimation,
                        offset: index * 0.1,
                        computedValue: _computedValues[index],
                      ),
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
}

/// Optimized animated item with isolate computation
class _IsolateOptimizedItem extends StatelessWidget {
  final AnimationItem item;
  final Animation<double> animation;
  final double offset;
  final double? computedValue;

  const _IsolateOptimizedItem({
    required this.item,
    required this.animation,
    required this.offset,
    this.computedValue,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: _StaticTitle(title: item.title),
      builder: (context, child) {
        final staggeredValue = ((animation.value + offset) % 1.0);

        return Card(
          margin: const EdgeInsets.all(8),
          child: Container(
            height: 150,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                RepaintBoundary(
                  child: _AnimatedImageContainer(
                    imageUrl: item.imageUrl,
                    animationValue: staggeredValue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      child!,
                      const SizedBox(height: 8),
                      // Show both raw and computed values
                      RepaintBoundary(
                        child: CustomPaint(
                          size: const Size(double.infinity, 20),
                          painter: _OptimizedProgressPainter(
                            progress: staggeredValue,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (computedValue != null)
                        Text(
                          'Computed: ${(computedValue! * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else
                        Text(
                          'Computing...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                RepaintBoundary(
                  child: Transform.rotate(
                    angle: staggeredValue * 2 * math.pi,
                    child: Icon(
                      Icons.settings,
                      size: 32,
                      color: Colors.green.withOpacity(staggeredValue),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StaticTitle extends StatelessWidget {
  final String title;

  const _StaticTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _AnimatedImageContainer extends StatelessWidget {
  final String imageUrl;
  final double animationValue;

  const _AnimatedImageContainer({
    required this.imageUrl,
    required this.animationValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2 * animationValue),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          cacheWidth: 200,
          cacheHeight: 200,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: Colors.grey[300],
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Icon(Icons.error),
            );
          },
        ),
      ),
    );
  }
}

class _OptimizedProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _OptimizedProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final backgroundPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(10),
      ),
      backgroundPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * progress, size.height),
        const Radius.circular(10),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _OptimizedProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
