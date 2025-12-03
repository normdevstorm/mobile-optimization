import 'package:flutter/material.dart';
import '../../widgets/rebuild_stats_overlay.dart';

/// Non-optimized image caching screen
/// Demonstrates uncached image loading - re-downloads on every rebuild
class UncachedImageScreen extends StatefulWidget {
  const UncachedImageScreen({super.key});

  @override
  State<UncachedImageScreen> createState() => _UncachedImageScreenState();
}

class _UncachedImageScreenState extends State<UncachedImageScreen> {
  final int _rebuildCount = 0;

  @override
  void dispose() {
    // TODO: implement
    // 1. Evict the image from the cache
    const NetworkImage("https://picsum.photos/600/300?random=1").evict();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('❌ Uncached Images'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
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
                                    'Uncached Image Problems',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red[700],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '❌ Image.network() re-downloads every time\n'
                                    '❌ No disk cache\n'
                                    '❌ No memory cache\n'
                                    '❌ Widget rebuilds trigger re-downloads\n'
                                    '❌ High bandwidth usage\n'
                                    '❌ Slow loading on every rebuild',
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
                const SizedBox(height: 16),
                // Image section
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Image (Re-downloads on every rebuild):',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // ❌ BAD: Image.network - no caching
                        Container(
                          width: double.infinity,
                          height: 300,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              'https://picsum.photos/600/300?random=1',
                              fit: BoxFit.cover,
                              // ❌ BAD: No caching parameters
                              cacheWidth: null,
                              cacheHeight: null,

                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: Colors.grey[200],
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Stats
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Impact:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '• Estimated downloads: $_rebuildCount',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          '• Wasted bandwidth: ${_rebuildCount * 50} KB (estimated)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'If this was a real app with many users, this would be extremely expensive!',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange[900],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          const RebuildStatsOverlay(),
        ],
      ),
    );
  }
}
