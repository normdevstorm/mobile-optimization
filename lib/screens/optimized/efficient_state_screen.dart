import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/performance_metrics_panel.dart';
import '../../widgets/rebuild_tracker_widget.dart';
import '../../widgets/rebuild_stats_overlay.dart';
import '../../models/list_item_model.dart';
import '../../providers/items_provider.dart';

/// Optimized state management using Provider with selective rebuilding
/// Only the widgets that need to update are rebuilt
/// Uses Flutter Timeline API for accurate profiling
class EfficientStateScreen extends StatefulWidget {
  const EfficientStateScreen({super.key});

  @override
  State<EfficientStateScreen> createState() => _EfficientStateScreenState();
}

class _EfficientStateScreenState extends State<EfficientStateScreen> {
  bool _showMetrics = true;

  @override
  Widget build(BuildContext context) {
    return RebuildTracker(
      name: 'EfficientStateScreen',
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: const Text('State Mgmt - Optimized'),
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
                    screenName: 'State Management (Optimized)',
                  ),
                const _OptimizationsCard(),
                const _FilterBar(), // ✅ Only rebuilds filter bar
                const Expanded(
                  child: _OptimizedList(), // ✅ Selective item rebuilds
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
}

/// Optimizations info card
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
                  'Efficient State Management',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '• Provider with Selector for granular rebuilds\n'
              '• Only changed items rebuild\n'
              '• Filter changes don\'t rebuild items\n'
              '• 95%+ less rebuilds!',
              style: TextStyle(fontSize: 12, color: Colors.green[900]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filter bar that rebuilds independently
class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return RebuildTracker(
      name: 'FilterBar',
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Consumer<ItemsProvider>(
                builder: (context, provider, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: provider.currentFilter == FilterType.all,
                        onSelected: (_) =>
                            provider.changeFilter(FilterType.all),
                      ),
                      FilterChip(
                        label: const Text('Liked'),
                        selected: provider.currentFilter == FilterType.liked,
                        onSelected: (_) =>
                            provider.changeFilter(FilterType.liked),
                      ),
                      FilterChip(
                        label: const Text('Not Liked'),
                        selected: provider.currentFilter == FilterType.notLiked,
                        onSelected: (_) =>
                            provider.changeFilter(FilterType.notLiked),
                      ),
                    ],
                  );
                },
              ),
              Consumer<ItemsProvider>(
                builder: (context, provider, child) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Showing ${provider.filteredItems.length} items | ${provider.likedCount} liked',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stats bar showing rebuild count
class _StatsBar extends StatelessWidget {
  const _StatsBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.green[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Consumer<ItemsProvider>(
        builder: (context, provider, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 16, color: Colors.green),
              const SizedBox(width: 8),
              Text(
                'Selective Rebuilds: ${provider.selectiveRebuildCount} | Liked: ${provider.likedCount}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Optimized list with selective rebuilding
class _OptimizedList extends StatelessWidget {
  const _OptimizedList();

  @override
  Widget build(BuildContext context) {
    return RebuildTracker(
      name: 'OptimizedList',
      child: Selector<ItemsProvider, List<int>>(
        // ✅ GOOD: Only track item IDs, not the full items
        selector: (context, provider) =>
            provider.filteredItems.map((item) => item.id).toList(),
        shouldRebuild: (previous, current) {
          // Only rebuild the list structure if the IDs changed (filtering)
          if (previous.length != current.length) return true;
          for (int i = 0; i < previous.length; i++) {
            if (previous[i] != current[i]) return true;
          }
          return false;
        },
        builder: (context, itemIds, child) {
          return ListView.builder(
            itemCount: itemIds.length,
            itemBuilder: (context, index) {
              final itemId = itemIds[index];
              // ✅ GOOD: Use Selector to rebuild only when this item changes
              return _OptimizedListItem(itemId: itemId);
            },
          );
        },
      ),
    );
  }
}

/// Optimized list item using Selector for surgical rebuilds
class _OptimizedListItem extends StatelessWidget {
  final int itemId;

  const _OptimizedListItem({
    required this.itemId,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ GOOD: Only rebuilds when THIS specific item's VALUES change
    return RebuildTracker(
      name: 'ListItem_$itemId',
      child: Selector<ItemsProvider, ListItemModel>(
        selector: (context, provider) => provider.getItem(itemId),
        shouldRebuild: (previous, current) {
          // Use value equality - only rebuild if the item's content changed
          // This prevents rebuilds when filtering or other items change
          return previous != current; // Uses == operator from ListItemModel
        },
        builder: (context, item, child) {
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
                onPressed: () {
                  // ✅ GOOD: Only this item will rebuild
                  context.read<ItemsProvider>().toggleLike(itemId);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
