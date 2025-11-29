import 'package:flutter/material.dart';
import '../services/rebuild_tracker_service.dart';
import '../services/performance_monitor_service.dart';

/// Widget that displays comprehensive performance metrics
/// Uses Flutter's built-in APIs and DevTools integration
class PerformanceMetricsPanel extends StatefulWidget {
  final String screenName;

  const PerformanceMetricsPanel({
    super.key,
    required this.screenName,
  });

  @override
  State<PerformanceMetricsPanel> createState() =>
      _PerformanceMetricsPanelState();
}

class _PerformanceMetricsPanelState extends State<PerformanceMetricsPanel> {
  final _rebuildTracker = RebuildTrackerService();
  final _performanceMonitor = PerformanceMonitorService();
  Map<String, dynamic>? _rebuildMetrics;

  @override
  void initState() {
    super.initState();
    _performanceMonitor.startMonitoring(widget.screenName);

    _rebuildTracker.metricsStream.listen((metrics) {
      if (mounted) {
        setState(() {
          _rebuildMetrics = metrics;
        });
      }
    });
  }

  @override
  void dispose() {
    _performanceMonitor.stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics, size: 20, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Performance Metrics',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Tooltip(
                  message: 'Open Flutter DevTools for detailed profiling',
                  child: Icon(Icons.info_outline,
                      size: 16, color: Colors.grey[600]),
                ),
              ],
            ),
            const Divider(height: 16),

            // FPS and Frame metrics
            StreamBuilder(
              stream: _performanceMonitor.metricsStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for metrics...');
                }

                final metrics = snapshot.data!;
                return Column(
                  children: [
                    _buildMetricRow(
                      'FPS',
                      '${metrics.fps.toStringAsFixed(1)}',
                      metrics.fps >= 55 ? Colors.green : Colors.red,
                      icon: Icons.speed,
                    ),
                    _buildMetricRow(
                      'Frame Time',
                      '${metrics.buildTimeMs.toStringAsFixed(1)} ms',
                      metrics.buildTimeMs <= 16.67
                          ? Colors.green
                          : Colors.orange,
                      icon: Icons.timer,
                    ),
                    _buildMetricRow(
                      'Jank Events',
                      '${metrics.jankCount}',
                      metrics.jankCount == 0 ? Colors.green : Colors.red,
                      icon: Icons.warning,
                    ),
                    _buildMetricRow(
                      'Memory',
                      '${metrics.memoryUsageMB.toStringAsFixed(1)} MB',
                      Colors.blue,
                      icon: Icons.memory,
                    ),
                  ],
                );
              },
            ),

            const Divider(height: 16),

            // Rebuild metrics
            if (_rebuildMetrics != null) ...[
              const Text(
                'Widget Rebuild Tracking',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              _buildRebuildMetrics(),
            ],

            const SizedBox(height: 8),

            // DevTools hint
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline,
                      size: 16, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Open DevTools Timeline for detailed profiling',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue[900],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, Color color,
      {required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRebuildMetrics() {
    if (_rebuildMetrics == null) return const SizedBox();

    final buildCounts = _rebuildMetrics!['buildCounts'] as Map<String, int>;
    final totalBuilds = _rebuildMetrics!['totalBuilds'] as int;
    final averageDurations =
        _rebuildMetrics!['averageDurations'] as Map<String, Duration>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMetricRow(
          'Total Rebuilds',
          '$totalBuilds',
          totalBuilds < 10
              ? Colors.green
              : (totalBuilds < 50 ? Colors.orange : Colors.red),
          icon: Icons.refresh,
        ),
        const SizedBox(height: 4),
        ...buildCounts.entries.take(3).map((entry) {
          final avgDuration = averageDurations[entry.key] ?? Duration.zero;
          return Padding(
            padding: const EdgeInsets.only(left: 24, top: 2),
            child: Text(
              '${entry.key}: ${entry.value} (${avgDuration.inMicroseconds}μs)',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[700],
              ),
            ),
          );
        }),
      ],
    );
  }
}
