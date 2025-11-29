import 'package:flutter/material.dart';
import '../services/rebuild_tracker_service.dart';

/// Overlay that shows rebuild statistics in real-time
/// Displays exact widget rebuild counts as they happen
class RebuildStatsOverlay extends StatelessWidget {
  final bool compact;

  const RebuildStatsOverlay({
    super.key,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: RebuildTrackerService().metricsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final metrics = snapshot.data!;
        final buildCounts = metrics['buildCounts'] as Map<String, int>;
        final totalBuilds = metrics['totalBuilds'] as int;

        if (totalBuilds == 0) {
          return const SizedBox.shrink();
        }

        return Positioned(
          top: compact ? 80 : 100,
          right: 8,
          child: Material(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(12),
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(12),
              constraints: BoxConstraints(
                maxWidth: compact ? 180 : 250,
                maxHeight: compact ? 200 : 300,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.refresh,
                        color: Colors.amber,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Rebuilds: $totalBuilds',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _buildWidgetList(buildCounts, compact),
                      ),
                    ),
                  ),
                  if (buildCounts.length > (compact ? 3 : 5))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '+${buildCounts.length - (compact ? 3 : 5)} more widgets...',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildWidgetList(Map<String, int> buildCounts, bool compact) {
    final sortedEntries = buildCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // Sort by count descending

    return sortedEntries.take(compact ? 3 : 5).map((entry) {
      final color = _getColorForCount(entry.value);

      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _formatWidgetName(entry.key),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: color, width: 1),
              ),
              child: Text(
                '${entry.value}',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  String _formatWidgetName(String name) {
    // Shorten long names
    if (name.length > 20) {
      return '...${name.substring(name.length - 17)}';
    }
    return name;
  }

  Color _getColorForCount(int count) {
    if (count == 1) return Colors.green;
    if (count <= 5) return Colors.lightGreen;
    if (count <= 20) return Colors.yellow;
    if (count <= 100) return Colors.orange;
    return Colors.red;
  }
}

/// Card widget showing detailed rebuild statistics
class RebuildStatsCard extends StatelessWidget {
  const RebuildStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: RebuildTrackerService().metricsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[600]),
                  const SizedBox(width: 12),
                  const Text('Waiting for rebuild data...'),
                ],
              ),
            ),
          );
        }

        final metrics = snapshot.data!;
        final buildCounts = metrics['buildCounts'] as Map<String, int>;
        final totalBuilds = metrics['totalBuilds'] as int;
        final averageDurations =
            metrics['averageDurations'] as Map<String, Duration>;

        final uniqueWidgets = buildCounts.length;
        final avgDuration = averageDurations.values.isEmpty
            ? Duration.zero
            : Duration(
                microseconds: averageDurations.values
                        .map((d) => d.inMicroseconds)
                        .reduce((a, b) => a + b) ~/
                    averageDurations.length,
              );

        return Card(
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.analytics, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Rebuild Statistics',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _buildStatRow(
                  'Total Rebuilds',
                  '$totalBuilds',
                  totalBuilds == 0
                      ? Colors.grey
                      : (totalBuilds <= 10
                          ? Colors.green
                          : (totalBuilds <= 100 ? Colors.orange : Colors.red)),
                  Icons.refresh,
                ),
                const SizedBox(height: 12),
                _buildStatRow(
                  'Unique Widgets',
                  '$uniqueWidgets',
                  Colors.blue,
                  Icons.widgets,
                ),
                const SizedBox(height: 12),
                _buildStatRow(
                  'Avg Build Time',
                  '${avgDuration.inMicroseconds}μs',
                  avgDuration.inMicroseconds < 100
                      ? Colors.green
                      : (avgDuration.inMicroseconds < 1000
                          ? Colors.orange
                          : Colors.red),
                  Icons.timer,
                ),
                if (buildCounts.isNotEmpty) ...[
                  const Divider(height: 24),
                  const Text(
                    'Top Rebuilt Widgets:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._buildTopWidgets(buildCounts),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTopWidgets(Map<String, int> buildCounts) {
    final sortedEntries = buildCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedEntries.take(5).map((entry) {
      return Padding(
        padding: const EdgeInsets.only(left: 24, top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                entry.key,
                style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${entry.value}x',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: entry.value > 100 ? Colors.red : Colors.orange,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
