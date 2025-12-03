import 'package:flutter/material.dart';
import 'dart:async';
import '../../widgets/rebuild_stats_overlay.dart';

/// Non-optimized memory screen demonstrating poor practices
/// Problems:
/// 1. Unnecessary widget rebuilds causing memory leaks
/// 2. High-resolution images without caching
/// 3. Excessive animations
/// 4. Objects not disposed properly
/// 5. Loading all data at once (no pagination)
/// 6. ❌ RESOURCE LEAKS: Streams/timers not disposed
class MemoryLeakScreen extends StatefulWidget {
  const MemoryLeakScreen({super.key});

  @override
  State<MemoryLeakScreen> createState() => _MemoryLeakScreenState();
}

class _MemoryLeakScreenState extends State<MemoryLeakScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController1;
  late AnimationController _animationController2;
  late AnimationController _animationController3;
  late AnimationController _animationController4;
  late AnimationController _animationController5;

  Timer? _timer;

  // ❌ BAD: Stream controller not properly disposed
  late StreamController<String> _dataStream;

  // ❌ BAD: Loading all 1000 items at once in memory
  late List<ImageItem> _allItems;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeStream();
    _loadAllData();
    _startTimerThatTriggersRebuilds();
  }

  void _initializeAnimations() {
    // ❌ BAD: 5 separate animation controllers (excessive animations)
    _animationController1 = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animationController2 = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animationController3 = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animationController4 = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animationController5 = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  void _initializeStream() {
    // ❌ BAD: Stream created but never disposed (resource leak!)
    _dataStream = StreamController<String>();

    // Simulate continuous data emission (not disposed = memory leak)
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_dataStream.isClosed) {
        _dataStream.add('Data at ${DateTime.now()}');
      }
    });
    // ❌ BAD: Timer created but never cancelled
  }

  void _loadAllData() {
    // ❌ BAD: Load all 1000 items immediately
    _allItems = List.generate(
      1000,
      (index) => ImageItem(
        id: index,
        title: 'Item #$index',
        imageUrl: 'https://picsum.photos/400/300?random=$index',
        description: 'High resolution image #$index with lots of metadata',
      ),
    );
  }

  void _startTimerThatTriggersRebuilds() {
    // ❌ BAD: Timer triggers setState every 500ms (causes constant rebuilds!)
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          // This triggers rebuild of ENTIRE widget tree!
        });
      }
    });
  }

  @override
  void dispose() {
    // ⚠️ BAD: Stream not disposed (RESOURCE LEAK!)
    // ⚠️ BAD: Timer from _initializeStream never cancelled

    // These are disposed:
    _animationController1.dispose();
    _animationController2.dispose();
    _animationController3.dispose();
    _animationController4.dispose();
    _animationController5.dispose();
    _timer?.cancel();

    // ❌ MISSING: _dataStream.close(); (MEMORY LEAK!)

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('❌ Memory Leak'),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                                  'Memory Leak Problems',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red[700],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '❌ No pagination (1000 items)\n'
                                  '❌ No image caching\n'
                                  '❌ 5 animations per item\n'
                                  '❌ Constant rebuilds from timer\n'
                                  '❌ Streams/timers NOT disposed\n'
                                  '❌ Resource leaks (memory → ∞)',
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
              // Stream leak indicator
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: StreamBuilder<String>(
                  stream: _dataStream.stream,
                  builder: (context, snapshot) {
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        border: Border.all(color: Colors.orange),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.leak_add, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              snapshot.hasData
                                  ? 'Stream leak: ${snapshot.data}'
                                  : 'Stream leaking...continuous updates',
                              style: const TextStyle(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                  child: ListView(
                children: _allItems
                    .map(
                      (item) => _MemoryLeakyItem(
                        item: item,
                        animationController: _getAnimationController(item.id),
                      ),
                    )
                    .toList(),
              )
                  // itemCount: _allItems.length,
                  // itemBuilder: (context, index) {
                  //   return _MemoryLeakyItem(
                  //     item: _allItems[index],
                  //     animationController: _getAnimationController(index),
                  //   );
                  // },
                  // ),
                  ),
            ],
          ),
          const RebuildStatsOverlay(),
        ],
      ),
    );
  }

  AnimationController _getAnimationController(int index) {
    return [
      _animationController1,
      _animationController2,
      _animationController3,
      _animationController4,
      _animationController5,
    ][index % 5];
  }
}

/// Memory-leaky item widget
class _MemoryLeakyItem extends StatelessWidget {
  final ImageItem item;
  final AnimationController animationController;

  const _MemoryLeakyItem({
    required this.item,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // ❌ BAD: Full resolution image with no caching
            AnimatedBuilder(
              animation: animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 0.9 + animationController.value * 0.2,
                  child: child,
                );
              },
              child: Image.network(
                item.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            // ❌ BAD: Unnecessary animation
            AnimatedBuilder(
              animation: animationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: animationController.value * 6.28,
                  child: child,
                );
              },
              child: Icon(
                Icons.bookmark_border,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Image item model
class ImageItem {
  final int id;
  final String title;
  final String imageUrl;
  final String description;

  ImageItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.description,
  });
}
