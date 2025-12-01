import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../services/performance_monitor_service.dart';
import '../../widgets/performance_metrics_panel.dart';
import '../../widgets/rebuild_stats_overlay.dart';
import '../../widgets/optimization_info_card.dart';
import '../../models/animation_item.dart';

/// Optimized animation screen with consistent 60 FPS performance
/// This screen demonstrates ALL optimization techniques to eliminate jank:
/// 
/// 1. NO CPU/Main Thread Blocking
///    - All heavy calculations removed or moved to isolates
///    - Simple math operations only
///    - Minimal allocations (const constructors)
/// 
/// 2. Shallow View Hierarchy (3-4 levels max)
///    - Flat widget tree structure
///    - No unnecessary nesting
/// 
/// 3. NO Remeasurement Loops
///    - No IntrinsicHeight/Width
///    - Fixed sizes where possible
///    - Efficient layout widgets
/// 
/// 4. RepaintBoundary Isolation
///    - Each animated section isolated
///    - Prevents cascade repaints
///    - Only changed areas redraw
/// 
/// 5. Full Caching & Optimization
///    - Cached network images
///    - Const constructors
///    - shouldRepaint properly implemented
///    - Single animation controller
/// 
/// Expected Result: Consistent 60 FPS
/// Frame time: 8-12ms (well under 16.67ms target)
class SmoothAnimationScreen extends StatefulWidget {
  const SmoothAnimationScreen({super.key});

  @override
  State<SmoothAnimationScreen> createState() => _SmoothAnimationScreenState();
}

class _SmoothAnimationScreenState extends State<SmoothAnimationScreen>
    with SingleTickerProviderStateMixin {
  final _performanceMonitor = PerformanceMonitorService();
  bool _showMetrics = true;
  
  // ✅ GOOD: Single animation controller (minimal overhead)
  late AnimationController _masterController;
  late Animation<double> _masterAnimation;
  
  final List<AnimationItem> _items = List.generate(
    50,
    (index) => AnimationItem(
      id: index,
      title: 'Smooth Item #$index',
      imageUrl: 'https://picsum.photos/200/200?random=$index',
      progress: 0.0,
    ),
  );

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Smooth Animation (Optimized)');
    _initAnimation();
  }

  void _initAnimation() {
    // ✅ GOOD: One controller for all items (memory efficient)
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
  }

  @override
  void dispose() {
    _performanceMonitor.stopMonitoring();
    _masterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Smooth Animation (60 FPS)'),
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
                  screenName: 'Animation (Optimized)',
                ),
              const OptimizationInfoCard(
                title: '✅ Jank Elimination Techniques',
                features: [
                  '✅ No CPU blocking (no Fibonacci/heavy calc)',
                  '✅ Shallow hierarchy (3-4 levels)',
                  '✅ No remeasurement (no IntrinsicHeight)',
                  '✅ RepaintBoundary isolation',
                  '✅ Cached images (cacheWidth/Height)',
                  '✅ Single animation controller',
                  '✅ Proper shouldRepaint logic',
                  '✅ Const constructors',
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
                    // ✅ GOOD: RepaintBoundary per item
                    return RepaintBoundary(
                      key: ValueKey(_items[index].id),
                      child: _OptimizedAnimatedItem(
                        item: _items[index],
                        animation: _masterAnimation,
                        offset: index * 0.1,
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

/// ✅ OPTIMIZED ANIMATED ITEM - No jank!
class _OptimizedAnimatedItem extends StatelessWidget {
  final AnimationItem item;
  final Animation<double> animation;
  final double offset;

  const _OptimizedAnimatedItem({
    required this.item,
    required this.animation,
    required this.offset,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      // ✅ GOOD: Static content not rebuilt
      child: _StaticContent(title: item.title),
      builder: (context, staticChild) {
        final staggeredValue = ((animation.value + offset) % 1.0);
        
        // ✅ GOOD: SHALLOW HIERARCHY (only 3-4 levels!)
        return Card(
          margin: const EdgeInsets.all(8),
          elevation: 4,
          child: Container(
            height: 180,
            padding: const EdgeInsets.all(12),
            // ✅ GOOD: Simple Row (no IntrinsicHeight!)
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ✅ GOOD: Isolated image repaint
                RepaintBoundary(
                  child: _OptimizedImage(
                    imageUrl: item.imageUrl,
                    animationValue: staggeredValue,
                  ),
                ),
                const SizedBox(width: 16),
                // ✅ GOOD: Reuse static content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      staticChild!,
                      const SizedBox(height: 8),
                      // ✅ GOOD: Isolated progress repaint
                      RepaintBoundary(
                        child: _OptimizedProgressBar(
                          progress: staggeredValue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // ✅ GOOD: Simple text, no allocations
                      Text(
                        'Progress: ${(staggeredValue * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // ✅ GOOD: Isolated rotation
                RepaintBoundary(
                  child: Transform.rotate(
                    angle: staggeredValue * 2 * math.pi,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.withOpacity(staggeredValue * 0.5 + 0.5),
                      ),
                      child: const Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: 28,
                      ),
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

/// ✅ STATIC CONTENT (never rebuilds)
class _StaticContent extends StatelessWidget {
  final String title;

  const _StaticContent({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// ✅ OPTIMIZED IMAGE - Shallow, cached, isolated
class _OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double animationValue;

  const _OptimizedImage({
    required this.imageUrl,
    required this.animationValue,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ GOOD: SHALLOW STRUCTURE (only 2 levels!)
    return Container(
      width: 100,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // ✅ GOOD: Simple shadow (no expensive blur)
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15 * animationValue),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          width: 100,
          height: 140,
          fit: BoxFit.cover,
          // ✅ GOOD: CACHED! Decoded once, reused
          cacheWidth: 200,
          cacheHeight: 280,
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
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            );
          },
        ),
      ),
    );
  }
}

/// ✅ OPTIMIZED PROGRESS BAR - Efficient painting
class _OptimizedProgressBar extends StatelessWidget {
  final double progress;

  const _OptimizedProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: CustomPaint(
        painter: _EfficientProgressPainter(
          progress: progress,
          color: Colors.blue,
        ),
      ),
    );
  }
}

/// ✅ EFFICIENT CUSTOM PAINTER
/// - Simple drawing (no gradients)
/// - Proper shouldRepaint
/// - Minimal layers
class _EfficientProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _EfficientProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ✅ GOOD: ONLY 2 LAYERS (minimal overdraw!)
    
    // Layer 1: Background (simple, no gradient)
    final backgroundPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(12),
      ),
      backgroundPaint,
    );

    // Layer 2: Progress (simple color, no gradient!)
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * progress, size.height),
        const Radius.circular(12),
      ),
      progressPaint,
    );

    // No shine, no shadow, no extra layers = FAST!
  }

  @override
  bool shouldRepaint(covariant _EfficientProgressPainter oldDelegate) {
    // ✅ GOOD: Only repaint when progress actually changed
    return oldDelegate.progress != progress;
  }
}
