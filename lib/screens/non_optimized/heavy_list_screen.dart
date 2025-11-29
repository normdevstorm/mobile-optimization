import 'package:flutter/material.dart';
import '../../services/performance_monitor_service.dart';
import '../../widgets/metrics_card.dart';

/// Non-optimized list implementation with common performance issues
class HeavyListScreen extends StatefulWidget {
  const HeavyListScreen({super.key});

  @override
  State<HeavyListScreen> createState() => _HeavyListScreenState();
}

class _HeavyListScreenState extends State<HeavyListScreen> {
  final _performanceMonitor = PerformanceMonitorService();
  List<int> items = List.generate(1000, (index) => index);
  bool _showMetrics = false;

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Heavy List (Non-Optimized)');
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
        title: const Text('Heavy List - Non-Optimized'),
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
                  return MetricsCard(metrics: snapshot.data!);
                }
                return const SizedBox();
              },
            ),
          _buildIssuesCard(),
          Expanded(
            // ❌ BAD: Using ListView instead of ListView.builder
            // Creates ALL widgets at once, causing performance issues
            child: ListView(
              children: items.map((index) {
                // ❌ BAD: Creating new widget for each item without const
                // ❌ BAD: No keys for efficient widget reuse
                return HeavyListItem(
                  index: index,
                  onTap: () => _onItemTap(index),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItems,
        child: const Icon(Icons.add),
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
              '• Using ListView instead of ListView.builder\n'
              '• No widget keys for efficient reuse\n'
              '• Heavy widgets without const constructors\n'
              '• setState rebuilds entire list',
              style: TextStyle(fontSize: 12, color: Colors.red[900]),
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTap(int index) {
    // ❌ BAD: setState causes full widget rebuild
    setState(() {
      items[index] = items[index] * -1; // Toggle selection
    });
  }

  void _addItems() {
    // ❌ BAD: Adding many items at once causes lag
    setState(() {
      items.addAll(List.generate(100, (i) => items.length + i));
    });
  }
}

/// Heavy widget without optimization
class HeavyListItem extends StatelessWidget {
  final int index;
  final VoidCallback onTap;

  // ❌ BAD: Not using const constructor
  HeavyListItem({
    super.key,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ❌ BAD: Heavy computation in build method
    final isSelected = index < 0;
    final displayIndex = isSelected ? -index : index;

    // ❌ BAD: Creating new Color object every build
    final backgroundColor = isSelected
        ? Colors.blue[100]
        : (displayIndex % 2 == 0 ? Colors.white : Colors.grey[100]);

    return Container(
      // ❌ BAD: No RepaintBoundary to isolate repaints
      margin: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      child: Material(
        color: backgroundColor,
        elevation: isSelected ? 4 : 1,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                // ❌ BAD: Creating complex widgets without caching
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors
                        .primaries[displayIndex % Colors.primaries.length],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${displayIndex % 100}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Item #$displayIndex',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap to ${isSelected ? "deselect" : "select"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      // ❌ BAD: Complex layout calculations in build
                      SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: (displayIndex % 100) / 100,
                        backgroundColor: Colors.grey[300],
                      ),
                    ],
                  ),
                ),
                if (isSelected) Icon(Icons.check_circle, color: Colors.blue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
