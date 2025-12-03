import 'package:flutter/material.dart';
import '../../widgets/optimization_info_card.dart';

/// Optimized list screen using lazy loading
/// Demonstrates good performance with ListView.builder
/// - Only visible items built
/// - Network requests staggered as user scrolls
/// - Low memory usage
/// - Fast initial load
class LazyLoadingScreen extends StatefulWidget {
  const LazyLoadingScreen({super.key});

  @override
  State<LazyLoadingScreen> createState() => _LazyLoadingScreenState();
}

class _LazyLoadingScreenState extends State<LazyLoadingScreen> {
  final int _itemCount = 150;
  final Stopwatch _stopwatch = Stopwatch();
  int _imagesLoadedCount = 0;
  String _status = "Monitoring...";

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
  }

  void _onImageLoaded() {
    // In Lazy loading, we will NEVER reach 50 unless the user scrolls to bottom.
    // We update the timer based on the last loaded image.
    _imagesLoadedCount++;
    if (mounted) {
      setState(() {
        _status =
            "✅ Loaded $_imagesLoadedCount visible images (Timer: ${_stopwatch.elapsedMilliseconds}ms)";
      });
    }
  }

  @override
  void dispose() {
    // ✅ GOOD: Clear image cache when leaving screen
    imageCache.clear();
    imageCache.clearLiveImages();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Lazy Loading (Optimized)'),
        elevation: 0,
      ),
      body: Column(
        children: [
          const OptimizationInfoCard(
            title: '✅ Optimized: Lazy Loading',
            features: [
              'ListView.builder pattern',
              'Only visible items built',
              'Network requests staggered',
              'Low memory footprint',
              'Fast initial render',
              'Smooth scrolling',
              'Efficient resource usage',
            ],
            backgroundColor: Color(0xFFE8F5E9),
            iconColor: Colors.green,
            textColor: Colors.black87,
            icon: Icons.check_circle,
          ),
          Container(
            color: Colors.green[100],
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📊 Loading Status:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _status,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Images visible: $_imagesLoadedCount/$_itemCount',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                const Text(
                  '💡 Scroll to load more images on demand',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            // ✅ GOOD: ListView.builder only builds visible items
            child: ListView.builder(
              itemCount: _itemCount,
              itemBuilder: (context, index) {
                return TrackedImage(
                  index: index,
                  onLoaded: _onImageLoaded,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget that tracks when an image finishes loading
class TrackedImage extends StatefulWidget {
  final int index;
  final VoidCallback onLoaded;

  const TrackedImage({
    required this.index,
    required this.onLoaded,
    super.key,
  });

  @override
  State<TrackedImage> createState() => _TrackedImageState();
}

class _TrackedImageState extends State<TrackedImage> {
  @override
  void initState() {
    super.initState();
    // Unique URL to prevent caching for this demo
    final imageUrl = "https://picsum.photos/id/${widget.index + 10}/400/200";

    // We use a listener to detect exactly when the image stream completes
    final ImageStream stream =
        NetworkImage(imageUrl).resolve(ImageConfiguration.empty);
    stream.addListener(ImageStreamListener((_, __) {
      if (mounted) widget.onLoaded();
    }));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Image ${widget.index}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: Image.network(
              "https://picsum.photos/id/${widget.index + 10}/400/200",
              fit: BoxFit.cover,
              loadingBuilder: (ctx, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (ctx, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.error, color: Colors.red),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
