import 'package:flutter/material.dart';
import '../models/performance_metrics.dart';

class MetricsCard extends StatelessWidget {
  final PerformanceMetrics metrics;
  final bool compact;

  const MetricsCard({
    super.key,
    required this.metrics,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Card(
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetric('FPS', metrics.fps.toStringAsFixed(1), Colors.blue),
              _buildMetric(
                  'Memory',
                  '${metrics.memoryUsageMB.toStringAsFixed(0)}MB',
                  Colors.green),
              _buildMetric(
                  'CPU',
                  '${metrics.cpuUsagePercent.toStringAsFixed(0)}%',
                  Colors.orange),
              _buildMetric('Jank', '${metrics.jankCount}', Colors.red),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Performance Metrics',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                _buildScoreBadge(metrics.performanceScore),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailedMetric(
                    'FPS',
                    metrics.fps.toStringAsFixed(1),
                    Icons.speed,
                    Colors.blue,
                    maxValue: 60,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDetailedMetric(
                    'Memory',
                    '${metrics.memoryUsageMB.toStringAsFixed(1)} MB',
                    Icons.memory,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDetailedMetric(
                    'CPU',
                    '${metrics.cpuUsagePercent.toStringAsFixed(1)}%',
                    Icons.settings,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDetailedMetric(
                    'Jank',
                    '${metrics.jankCount} / ${metrics.frameCount}',
                    Icons.warning,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDetailedMetric(
                    'Build Time',
                    '${metrics.buildTimeMs.toStringAsFixed(2)} ms',
                    Icons.build,
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDetailedMetric(
                    'Raster Time',
                    '${metrics.rasterTimeMs.toStringAsFixed(2)} ms',
                    Icons.brush,
                    Colors.teal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedMetric(
    String label,
    String value,
    IconData icon,
    Color color, {
    double? maxValue,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBadge(double score) {
    Color color;
    String label;

    if (score >= 80) {
      color = Colors.green;
      label = 'Excellent';
    } else if (score >= 60) {
      color = Colors.lightGreen;
      label = 'Good';
    } else if (score >= 40) {
      color = Colors.orange;
      label = 'Fair';
    } else {
      color = Colors.red;
      label = 'Poor';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${score.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
