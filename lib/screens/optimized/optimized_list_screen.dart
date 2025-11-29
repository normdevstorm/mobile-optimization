import 'package:flutter/material.dart';
import '../../services/performance_monitor_service.dart';
import '../../widgets/metrics_card.dart';

/// Optimized list implementation demonstrating best practices
class OptimizedListScreen extends StatefulWidget {
  const OptimizedListScreen({super.key});

  @override
  State<OptimizedListScreen> createState() => _OptimizedListScreenState();
}

class _OptimizedListScreenState extends State<OptimizedListScreen> {
  final _performanceMonitor = PerformanceMonitorService();
  final List<int> _items = List.generate(1000, (index) => index);
  final Set<int> _selectedItems = {};
  bool _showMetrics = false;

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring('Optimized List');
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
        title: const Text('Optimized List'),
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
            // ✅ GOOD: Using ListView.builder for lazy loading
            child: ListView.builder(
              itemCount: _items.length,
              // ✅ GOOD: Items are created only when needed
              itemBuilder: (context, index) {
                final itemValue = _items[index];
                final isSelected = _selectedItems.contains(itemValue);

                // ✅ GOOD: Using ValueKey for efficient widget reuse
                return OptimizedListItem(
                  key: ValueKey(itemValue),
                  index: itemValue,
                  isSelected: isSelected,
                  onTap: () => _toggleSelection(itemValue),
                );
              },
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

  void _toggleSelection(int item) {
    // ✅ GOOD: Only updating specific data, minimal rebuild
    setState(() {
      if (_selectedItems.contains(item)) {
        _selectedItems.remove(item);
      } else {
        _selectedItems.add(item);
      }
    });
  }

  void _addItems() {
    setState(() {
      _items.addAll(List.generate(100, (i) => _items.length + i));
    });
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
              '• ListView.builder for lazy loading\n'
              '• ValueKey for efficient widget reuse\n'
              '• const constructors where possible\n'
              '• RepaintBoundary for isolation\n'
              '• Minimal setState scope',
              style: TextStyle(fontSize: 12, color: Colors.green[900]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Optimized list item widget
class OptimizedListItem extends StatelessWidget {
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  // ✅ GOOD: Using const constructor where possible
  const OptimizedListItem({
    super.key,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ GOOD: RepaintBoundary isolates repaints to this widget only
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Material(
          color: isSelected
              ? Colors.blue[100]
              : (index % 2 == 0 ? Colors.white : Colors.grey[100]),
          elevation: isSelected ? 4 : 1,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // ✅ GOOD: Simple, efficient widget structure
                  _buildAvatar(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildContent(),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Colors.blue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.primaries[index % Colors.primaries.length],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          '${index % 100}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Item #$index',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap to ${isSelected ? "deselect" : "select"}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (index % 100) / 100,
          backgroundColor: Colors.grey[300],
        ),
      ],
    );
  }
}
