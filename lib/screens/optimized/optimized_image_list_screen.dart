import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/performance_monitor_service.dart';
import '../../widgets/metrics_card.dart';
import '../../core/constants/image_urls.dart';

/// Optimized image list with caching and lazy loading
class OptimizedImageListScreen extends StatefulWidget {
  const OptimizedImageListScreen({super.key});

  @override
  State<OptimizedImageListScreen> createState() =>
      _OptimizedImageListScreenState();
}

class _OptimizedImageListScreenState extends State<OptimizedImageListScreen> {
  final _performanceMonitor = PerformanceMonitorService();
  final List<String> imageUrls = ImageUrls.generate1000Images();
  bool _showMetrics = false;

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Optimized Image List');
  }

  @override
  void dispose() {
    _performanceMonitor.stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Images - Optimized'),
        actions: [
          IconButton(
            icon: Icon(_showMetrics ? Icons.visibility_off : Icons.visibility),
            onPressed: () {
              setState(() {
                _showMetrics = !_showMetrics;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showMetrics)
            StreamBuilder(
              stream: _performanceMonitor.metricsStream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return MetricsCard(metrics: snapshot.data!, compact: true);
                }
                return const SizedBox();
              },
            ),
          const _OptimizationsCard(),
          Expanded(
            // ✅ GOOD: Using GridView.builder for lazy loading
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.75,
              ),
              padding: const EdgeInsets.all(8),
              itemCount: imageUrls.length,
              // ✅ GOOD: Only builds visible items
              itemBuilder: (context, index) {
                return OptimizedImageCard(
                  key: ValueKey(imageUrls[index]),
                  imageUrl: imageUrls[index],
                  index: index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget showing optimization techniques used
class _OptimizationsCard extends StatelessWidget {
  const _OptimizationsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[700]),
                const SizedBox(width: 8),
                Text(
                  'Optimizations Applied',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '• GridView.builder for lazy loading\n'
              '• CachedNetworkImage with automatic caching\n'
              '• Placeholder and error handling\n'
              '• ValueKey for efficient widget reuse',
              style: TextStyle(fontSize: 12, color: Colors.green[900]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Optimized image card with caching
class OptimizedImageCard extends StatelessWidget {
  final String imageUrl;
  final int index;

  // ✅ GOOD: Using const constructor
  const OptimizedImageCard({
    super.key,
    required this.imageUrl,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ GOOD: RepaintBoundary isolates repaints
    return RepaintBoundary(
      child: Card(
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              // ✅ GOOD: CachedNetworkImage automatically caches
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                // ✅ GOOD: Fade-in animation for smooth loading
                fadeInDuration: const Duration(milliseconds: 200),
                fadeOutDuration: const Duration(milliseconds: 200),
                // ✅ GOOD: Placeholder while loading
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                // ✅ GOOD: Error widget if loading fails
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.grey[600]),
                      const SizedBox(height: 4),
                      Text(
                        'Failed',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                // ✅ GOOD: Memory cache settings
                memCacheWidth: 200, // Resize for memory efficiency
                memCacheHeight: 300,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Image #${index + 1}',
                style: const TextStyle(fontSize: 10),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
