import 'package:flutter/material.dart';
import '../../services/performance_monitor_service.dart';
import '../../widgets/metrics_card.dart';
import '../../core/constants/image_urls.dart';

/// Non-optimized image list with performance issues
class HeavyImageListScreen extends StatefulWidget {
  const HeavyImageListScreen({super.key});

  @override
  State<HeavyImageListScreen> createState() => _HeavyImageListScreenState();
}

class _HeavyImageListScreenState extends State<HeavyImageListScreen> {
  final _performanceMonitor = PerformanceMonitorService();
  final List<String> imageUrls = ImageUrls.generate1000Images();
  bool _showMetrics = false;

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Heavy Image List (Non-Optimized)');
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
        title: const Text('Images - Non-Optimized'),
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
          _buildIssuesCard(),
          Expanded(
            // ❌ BAD: Using GridView instead of GridView.builder
            // ❌ BAD: Using Image.network without caching
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(8),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: imageUrls.map((url) {
                // ❌ BAD: Creating all 1000 image widgets at once
                // ❌ BAD: No caching - downloads every time
                return _HeavyImageCard(imageUrl: url);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssuesCard() {
    return Card(
      margin: const EdgeInsets.all(8),
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red[700]),
                const SizedBox(width: 8),
                Text(
                  'Performance Issues',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '• GridView.count creates all 1000 widgets immediately\n'
              '• Image.network without caching - redownloads\n'
              '• No lazy loading - high memory usage\n'
              '• No image optimization or compression',
              style: TextStyle(fontSize: 12, color: Colors.red[900]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Heavy image card without optimization
class _HeavyImageCard extends StatelessWidget {
  final String imageUrl;

  // ❌ BAD: Not using const constructor
  const _HeavyImageCard({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            // ❌ BAD: Image.network without caching
            // Downloads image every time it appears on screen
            // No placeholder or error handling
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              // ❌ BAD: No error widget
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.error, size: 50),
                );
              },
              // ❌ BAD: No loading placeholder
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey[200],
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
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Image ${imageUrl.split('=').last}',
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
