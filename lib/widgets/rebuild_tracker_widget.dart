import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;
import '../services/rebuild_tracker_service.dart';

/// Widget that tracks rebuilds using Flutter's Timeline API
/// This integrates with Flutter DevTools Performance tab
class RebuildTracker extends StatelessWidget {
  final String name;
  final Widget child;
  final bool enabled;

  const RebuildTracker({
    super.key,
    required this.name,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled || (!kProfileMode && !kDebugMode)) {
      return child;
    }

    // Track this rebuild in Timeline (visible in DevTools)
    developer.Timeline.startSync('Widget Build: $name');

    // Also track in our service for metrics
    RebuildTrackerService().trackBuild(name);

    // Schedule the finish event after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      developer.Timeline.finishSync();
    });

    return child;
  }
}

/// Widget that displays real-time rebuild metrics
class RebuildMetricsOverlay extends StatefulWidget {
  final Widget child;
  final bool showOverlay;

  const RebuildMetricsOverlay({
    super.key,
    required this.child,
    this.showOverlay = true,
  });

  @override
  State<RebuildMetricsOverlay> createState() => _RebuildMetricsOverlayState();
}

class _RebuildMetricsOverlayState extends State<RebuildMetricsOverlay> {
  final _tracker = RebuildTrackerService();
  Map<String, dynamic>? _metrics;

  @override
  void initState() {
    super.initState();
    _tracker.metricsStream.listen((metrics) {
      if (mounted) {
        setState(() {
          _metrics = metrics;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.showOverlay && _metrics != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black.withOpacity(0.7),
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📊 Rebuild Metrics (Flutter Timeline API)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total Rebuilds: ${_metrics!['totalBuilds']}',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  ..._buildDetailedMetrics(),
                ],
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildDetailedMetrics() {
    if (_metrics == null) return [];

    final buildCounts = _metrics!['buildCounts'] as Map<String, int>;
    final averageDurations =
        _metrics!['averageDurations'] as Map<String, Duration>;

    return buildCounts.entries.take(5).map((entry) {
      final avgDuration = averageDurations[entry.key] ?? Duration.zero;
      return Padding(
        padding: const EdgeInsets.only(left: 8, top: 2),
        child: Text(
          '${entry.key}: ${entry.value} builds (avg: ${avgDuration.inMicroseconds}μs)',
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      );
    }).toList();
  }
}

/// Mixin for widgets to automatically track their rebuilds
mixin RebuildTrackerMixin<T extends StatefulWidget> on State<T> {
  final _tracker = RebuildTrackerService();
  String get widgetName;

  @override
  Widget build(BuildContext context) {
    _tracker.trackBuild(widgetName);
    return buildWithTracking(context);
  }

  Widget buildWithTracking(BuildContext context);
}
