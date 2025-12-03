import 'package:flutter/material.dart';
import '../../widgets/optimization_info_card.dart';

/// Non-optimized list screen using eager loading
/// Demonstrates poor performance with SingleChildScrollView + Column
/// - All items built immediately
/// - All network requests fire at once
/// - High memory usage
/// - Slow initial load
class EagerLoadingScreen extends StatefulWidget {
  const EagerLoadingScreen({super.key});

  @override
  State<EagerLoadingScreen> createState() => _EagerLoadingScreenState();
}

class _EagerLoadingScreenState extends State<EagerLoadingScreen> {
  final int _itemCount = 150;
  final Stopwatch _stopwatch = Stopwatch();
  int _imagesLoadedCount = 0;
  String _status = "Loading...";

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
  }

  void _onImageLoaded() {
    _imagesLoadedCount++;
    // Check if ALL images are done
    if (_imagesLoadedCount == _itemCount) {
      _stopwatch.stop();
      if (mounted) {
        setState(() {
          _status =
              "❌ All $_itemCount images loaded in: ${_stopwatch.elapsedMilliseconds}ms";
        });
      }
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
        title: const Text('❌ Eager Loading (Non-Optimized)'),
        elevation: 0,
      ),
      body: Column(
        children: [
          const OptimizationInfoCard(
            title: '❌ Non-Optimized: Eager Loading',
            features: [
              'SingleChildScrollView + Column',
              'ALL items built immediately',
              'ALL network requests fire at once',
              'High memory usage during load',
              'Slow initial rendering',
              'Poor scrolling performance',
              'No lazy loading benefits',
            ],
            backgroundColor: Color(0xFFFFEBEE),
            iconColor: Colors.red,
            textColor: Colors.black87,
            icon: Icons.cancel,
          ),
          Container(
            color: Colors.red[100],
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
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Images loaded: $_imagesLoadedCount/$_itemCount',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            // ❌ BAD: SingleChildScrollView builds entire Column immediately
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(_itemCount, (index) {
                  return TrackedImage(
                    index: index,
                    onLoaded: _onImageLoaded,
                  );
                }),
              ),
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
  // Track completion (success or failure) and clean up the listener
  late final String _imageUrl =
      "https://picsum.photos/id/${widget.index + 10}/400/200";
  late final ImageStreamListener _listener;
  late final ImageStream _stream;
  bool _completed = false;

  void _completeOnce() {
    if (_completed) return;
    _completed = true;
    if (mounted) widget.onLoaded();
    _stream.removeListener(_listener);
  }

  @override
  void initState() {
    super.initState();

    _stream = NetworkImage(_imageUrl).resolve(ImageConfiguration.empty);
    _listener = ImageStreamListener(
      // success
      (_, __) => _completeOnce(),
      // error
      onError: (Object _, StackTrace? __) => _completeOnce(),
    );
    _stream.addListener(_listener);
  }

  @override
  void dispose() {
    // Remove listener if still attached
    if (!_completed) {
      _stream.removeListener(_listener);
    }
    super.dispose();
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
