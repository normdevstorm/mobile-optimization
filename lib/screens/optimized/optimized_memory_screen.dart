import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../../widgets/rebuild_stats_overlay.dart';

/// Optimized memory screen demonstrating best practices
/// Solutions:
/// 1. Lazy loading with pagination (load only visible items)
/// 2. Proper image caching and sizing
/// 3. Minimal animations (only what's needed)
/// 4. Proper object disposal (streams, timers, controllers)
/// 5. Selective rebuilds (not entire tree)
class OptimizedMemoryScreen extends StatefulWidget {
  const OptimizedMemoryScreen({super.key});

  @override
  State<OptimizedMemoryScreen> createState() => _OptimizedMemoryScreenState();
}

class _OptimizedMemoryScreenState extends State<OptimizedMemoryScreen> {
  // ✅ GOOD: Pagination - load items in chunks
  static const int _itemsPerPage = 20;
  int _currentPage = 0;
  late List<ImageItem> _paginatedItems;

  final ScrollController _scrollController = ScrollController();

  // ✅ GOOD: Stream for data loading
  late StreamController<int> _itemCountStream;

  // ✅ GOOD: Timer reference for proper disposal
  Timer? _cleanupTimer;

  @override
  void initState() {
    super.initState();
    _paginatedItems = [];
    _itemCountStream = StreamController<int>();
    _loadMoreItems();
    _scrollController.addListener(_onScroll);
  }

  void _loadMoreItems() {
    // ✅ GOOD: Load only 20 items at a time
    final startIndex = _currentPage * _itemsPerPage;
    final endIndex = startIndex + _itemsPerPage;

    setState(() {
      for (int i = startIndex; i < endIndex && i < 1000; i++) {
        _paginatedItems.add(
          ImageItem(
            id: i,
            title: 'Item #$i',
            imageUrl: 'https://picsum.photos/400/300?random=$i',
            description: 'Optimized image #$i with caching',
          ),
        );
      }
      _currentPage++;
    });

    // ✅ GOOD: Update stream to notify listeners
    if (!_itemCountStream.isClosed) {
      _itemCountStream.add(_paginatedItems.length);
    }
  }

  void _onScroll() {
    // ✅ GOOD: Load more when approaching end of list
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {
      if (_paginatedItems.length < 1000) {
        _loadMoreItems();
      }
    }
  }

  @override
  void dispose() {
    // ✅ GOOD: Properly dispose ALL resources
    _scrollController.dispose();
    _itemCountStream.close(); // ✅ Close stream to prevent leaks
    _cleanupTimer?.cancel(); // ✅ Cancel any pending timers
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ Memory Optimized'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          Column(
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
                                  'Memory Optimized',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '✅ Pagination (20 items at a time)\n'
                                  '✅ CachedNetworkImage (memory + disk cache)\n'
                                  '✅ StreamController properly closed\n'
                                  '✅ Timers cancelled on dispose\n'
                                  '✅ No resource leaks (all disposed)\n'
                                  '✅ Selective rebuilds only',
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
              // Scroll indicator with stream listener
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StreamBuilder<int>(
                  stream: _itemCountStream.stream,
                  initialData: _paginatedItems.length,
                  builder: (context, snapshot) {
                    return Text(
                      'Loaded: ${snapshot.data ?? 0} items | Scroll to load more',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _paginatedItems.length,
                  itemBuilder: (context, index) {
                    // ✅ GOOD: Only rebuild individual items
                    return _OptimizedMemoryItem(
                      item: _paginatedItems[index],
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

/// Optimized item widget with minimal rebuilds
class _OptimizedMemoryItem extends StatelessWidget {
  final ImageItem item;

  const _OptimizedMemoryItem({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // ✅ GOOD: CachedNetworkImage with proper caching
            CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              // ✅ GOOD: Memory cache with max entries
              memCacheHeight: 160,
              memCacheWidth: 160,
              // ✅ GOOD: Placeholder
              placeholder: (context, url) => Container(
                color: Colors.grey[300],
                child: const Center(
                  child: SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              // ✅ GOOD: Error widget
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.error),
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
            // ✅ GOOD: No unnecessary animations
            Icon(
              Icons.bookmark_border,
              color: Colors.grey[600],
              size: 20,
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
