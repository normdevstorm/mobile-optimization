import 'package:flutter/material.dart';
import '../../widgets/performance_metrics_panel.dart';
import '../../widgets/rebuild_tracker_widget.dart';
import '../../widgets/rebuild_stats_overlay.dart';
import '../../models/list_item_model.dart';

/// Non-optimized state management with global setState
/// This rebuilds the ENTIRE list when ANY item changes
/// Uses Flutter Timeline API for accurate profiling
class InefficientStateScreen extends StatefulWidget {
  const InefficientStateScreen({super.key});

  @override
  State<InefficientStateScreen> createState() => _InefficientStateScreenState();
}

class _InefficientStateScreenState extends State<InefficientStateScreen> {
  bool _showMetrics = true;

  // ❌ BAD: All state at top level
  late List<ListItemModel> _allItems;
  FilterType _currentFilter = FilterType.all;

  // Image URLs from Lorem Picsum
  final List<String> _imageUrls = List.generate(
    200,
    (index) => 'https://picsum.photos/200/300?random=${index + 1}',
  );

  @override
  void initState() {
    super.initState();
    _initializeItems();
  }

  void _initializeItems() {
    _allItems = List.generate(
      1000,
      (index) => ListItemModel(
        id: index,
        title: 'Item #$index',
        imageUrl: _imageUrls[index % _imageUrls.length],
        isLiked: false,
        likeCount: (index * 3) % 100,
      ),
    );
  }

  // ❌ BAD: This function causes ALL 1000+ widgets to rebuild!
  void _toggleLike(int itemId) {
    setState(() {
      final index = _allItems.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        final item = _allItems[index];
        // Use copyWith to create new immutable object
        _allItems[index] = item.copyWith(
          isLiked: !item.isLiked,
          likeCount: item.likeCount + (item.isLiked ? -1 : 1),
        );
      }
    });
  }

  // ❌ BAD: Filtering also rebuilds everything
  void _changeFilter(FilterType filter) {
    setState(() {
      _currentFilter = filter;
    });
  }

  List<ListItemModel> get _filteredItems {
    switch (_currentFilter) {
      case FilterType.liked:
        return _allItems.where((item) => item.isLiked).toList();
      case FilterType.notLiked:
        return _allItems.where((item) => !item.isLiked).toList();
      case FilterType.all:
      default:
        return _allItems;
    }
  }

  @override
  Widget build(BuildContext context) {
    // ❌ BAD: build() is called every time, rebuilding everything!
    return RebuildTracker(
      name: 'InefficientStateScreen',
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: const Text('State Mgmt - Non-Optimized'),
              actions: [
                IconButton(
                  icon: Icon(
                      _showMetrics ? Icons.visibility_off : Icons.visibility),
                  tooltip: 'Toggle Metrics',
                  onPressed: () {
                    setState(() {
                      _showMetrics = !_showMetrics;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.analytics_outlined),
                  tooltip: 'Open DevTools for detailed profiling',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Run: flutter run --profile\nThen open DevTools Timeline tab'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: Column(
              children: [
                if (_showMetrics)
                  const PerformanceMetricsPanel(
                    screenName: 'State Management (Non-Optimized)',
                  ),
                _buildIssuesCard(),
                _buildFilterBar(),
                Expanded(
                  // ❌ BAD: ListView (not builder) + all widgets rebuild on any change
                  child: RebuildTracker(
                    name: 'InefficientList',
                    child: ListView.builder(
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];
                        // Every item widget is rebuilt on every setState!
                        return RebuildTracker(
                          name: 'InefficientListItem_${item.id}',
                          child: InefficiientListItem(
                            item: item,
                            onLikeToggle: () => _toggleLike(item.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rebuild stats overlay
          const RebuildStatsOverlay(),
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
                  'Inefficient State Management',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '• Global setState() rebuilds ALL 1000+ widgets\n'
              '• Tapping like on ONE item rebuilds EVERYTHING\n'
              '• Changing filter rebuilds ENTIRE list\n'
              '• No selective rebuilding',
              style: TextStyle(fontSize: 12, color: Colors.red[900]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _currentFilter == FilterType.all,
              onSelected: (_) => _changeFilter(FilterType.all),
            ),
            FilterChip(
              label: const Text('Liked'),
              selected: _currentFilter == FilterType.liked,
              onSelected: (_) => _changeFilter(FilterType.liked),
            ),
            FilterChip(
              label: const Text('Not Liked'),
              selected: _currentFilter == FilterType.notLiked,
              onSelected: (_) => _changeFilter(FilterType.notLiked),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inefficient list item that rebuilds completely
class InefficiientListItem extends StatelessWidget {
  final ListItemModel item;
  final VoidCallback onLikeToggle;

  const InefficiientListItem({
    super.key,
    required this.item,
    required this.onLikeToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.image, color: Colors.grey[600]);
              },
            ),
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${item.likeCount} likes'),
        trailing: IconButton(
          icon: Icon(
            item.isLiked ? Icons.favorite : Icons.favorite_border,
            color: item.isLiked ? Colors.red : Colors.grey,
          ),
          onPressed: onLikeToggle,
        ),
      ),
    );
  }
}
