import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../widgets/rebuild_stats_overlay.dart';

/// Optimized image caching screen
/// Demonstrates cached image loading with CachedNetworkImage
class CachedImageScreen extends StatefulWidget {
  const CachedImageScreen({super.key});

  @override
  State<CachedImageScreen> createState() => _CachedImageScreenState();
}

class _CachedImageScreenState extends State<CachedImageScreen> {
  final int _rebuildCount = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Cached Images'),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                    'Cached Image Benefits',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '✅ CachedNetworkImage caches images\n'
                                    '✅ Memory cache (fast in-app access)\n'
                                    '✅ Disk cache (persistent storage)\n'
                                    '✅ No re-downloads on rebuild\n'
                                    '✅ Instant display on subsequent loads\n'
                                    '✅ Minimal bandwidth usage',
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
                          'Image (Cached - loads instantly after first time):',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // ✅ GOOD: CachedNetworkImage with caching
                        Container(
                          width: double.infinity,
                          height: 300,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl:
                                  'https://picsum.photos/600/300?random=1',
                              fit: BoxFit.cover,
                              // ✅ GOOD: Memory cache sizing
                              memCacheHeight: 600,
                              memCacheWidth: 300,
                              // ✅ GOOD: Placeholder while loading
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              // ✅ GOOD: Error handling
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(Icons.error),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Action buttons
                //const SizedBox(height: 24),
                // Comparison table
                // Card(
                //   margin: const EdgeInsets.symmetric(horizontal: 16),
                //   color: Colors.blue[50],
                //   child: const Padding(
                //     padding: EdgeInsets.all(16),
                //     child: Column(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //         Text(
                //           'Caching Layers:',
                //           style: TextStyle(
                //             fontWeight: FontWeight.bold,
                //             fontSize: 14,
                //           ),
                //         ),
                //         SizedBox(height: 12),
                //         Row(
                //           children: [
                //             Expanded(
                //               flex: 1,
                //               child: Text('Layer',
                //                   style:
                //                       TextStyle(fontWeight: FontWeight.bold)),
                //             ),
                //             Expanded(
                //               flex: 1,
                //               child: Text('Speed',
                //                   style:
                //                       TextStyle(fontWeight: FontWeight.bold)),
                //             ),
                //             Expanded(
                //               flex: 2,
                //               child: Text('Duration',
                //                   style:
                //                       TextStyle(fontWeight: FontWeight.bold)),
                //             ),
                //           ],
                //         ),
                //         Divider(),
                //         Row(
                //           children: [
                //             Expanded(
                //               flex: 1,
                //               child: Text('Memory'),
                //             ),
                //             Expanded(
                //               flex: 1,
                //               child: Text('⚡ Instant'),
                //             ),
                //             Expanded(
                //               flex: 2,
                //               child: Text('While app running'),
                //             ),
                //           ],
                //         ),
                //         Row(
                //           children: [
                //             Expanded(
                //               flex: 1,
                //               child: Text('Disk'),
                //             ),
                //             Expanded(
                //               flex: 1,
                //               child: Text('🔥 Fast'),
                //             ),
                //             Expanded(
                //               flex: 2,
                //               child: Text('Persistent (days)'),
                //             ),
                //           ],
                //         ),
                //         Row(
                //           children: [
                //             Expanded(
                //               flex: 1,
                //               child: Text('Network'),
                //             ),
                //             Expanded(
                //               flex: 1,
                //               child: Text('⏳ Slow'),
                //             ),
                //             Expanded(
                //               flex: 2,
                //               child: Text('Every download'),
                //             ),
                //           ],
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                // const SizedBox(height: 24),
              ],
            ),
          ),
          const RebuildStatsOverlay(),
        ],
      ),
    );
  }
}
