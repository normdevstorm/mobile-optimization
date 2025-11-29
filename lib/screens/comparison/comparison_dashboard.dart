import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/performance_metrics.dart';
import '../../services/performance_monitor_service.dart';

class ComparisonDashboard extends StatefulWidget {
  const ComparisonDashboard({super.key});

  @override
  State<ComparisonDashboard> createState() => _ComparisonDashboardState();
}

class _ComparisonDashboardState extends State<ComparisonDashboard> {
  final _performanceMonitor = PerformanceMonitorService();

  @override
  Widget build(BuildContext context) {
    final history = _performanceMonitor.metricsHistory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Comparison'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              setState(() {
                _performanceMonitor.clearHistory();
              });
            },
            tooltip: 'Clear History',
          ),
        ],
      ),
      body: history.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryCards(history),
                  const SizedBox(height: 24),
                  _buildFpsChart(history),
                  const SizedBox(height: 24),
                  _buildMemoryChart(history),
                  const SizedBox(height: 24),
                  _buildComparisonTable(history),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Performance Data Yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Navigate through different screens to collect metrics',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(List<PerformanceMetrics> history) {
    // Group by screen name and calculate averages
    final Map<String, List<PerformanceMetrics>> groupedMetrics = {};
    for (final metric in history) {
      groupedMetrics.putIfAbsent(metric.screenName, () => []).add(metric);
    }

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: groupedMetrics.length,
        itemBuilder: (context, index) {
          final screenName = groupedMetrics.keys.elementAt(index);
          final metrics = groupedMetrics[screenName]!;
          final avgFps = metrics.map((m) => m.fps).reduce((a, b) => a + b) /
              metrics.length;
          final avgScore =
              metrics.map((m) => m.performanceScore).reduce((a, b) => a + b) /
                  metrics.length;

          return Card(
            margin: const EdgeInsets.only(right: 12),
            child: Container(
              width: 180,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    screenName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Avg FPS',
                              style:
                                  TextStyle(fontSize: 10, color: Colors.grey)),
                          Text(
                            avgFps.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Score',
                              style:
                                  TextStyle(fontSize: 10, color: Colors.grey)),
                          Text(
                            avgScore.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color:
                                  avgScore >= 70 ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFpsChart(List<PerformanceMetrics> history) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FPS Over Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  minY: 0,
                  maxY: 60,
                  lineBarsData: [
                    LineChartBarData(
                      spots: history.asMap().entries.map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value.fps);
                      }).toList(),
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemoryChart(List<PerformanceMetrics> history) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Memory Usage Over Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: history.asMap().entries.map((entry) {
                        return FlSpot(
                            entry.key.toDouble(), entry.value.memoryUsageMB);
                      }).toList(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable(List<PerformanceMetrics> history) {
    // Group by screen name
    final Map<String, List<PerformanceMetrics>> groupedMetrics = {};
    for (final metric in history) {
      groupedMetrics.putIfAbsent(metric.screenName, () => []).add(metric);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Screen Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(color: Colors.grey[300]!),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[200]),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Screen',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('FPS',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Memory',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Score',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                ...groupedMetrics.entries.map((entry) {
                  final metrics = entry.value;
                  final avgFps =
                      metrics.map((m) => m.fps).reduce((a, b) => a + b) /
                          metrics.length;
                  final avgMemory = metrics
                          .map((m) => m.memoryUsageMB)
                          .reduce((a, b) => a + b) /
                      metrics.length;
                  final avgScore = metrics
                          .map((m) => m.performanceScore)
                          .reduce((a, b) => a + b) /
                      metrics.length;

                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(entry.key,
                            style: const TextStyle(fontSize: 12)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(avgFps.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 12)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('${avgMemory.toStringAsFixed(0)}MB',
                            style: const TextStyle(fontSize: 12)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          avgScore.toStringAsFixed(0),
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                avgScore >= 70 ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
