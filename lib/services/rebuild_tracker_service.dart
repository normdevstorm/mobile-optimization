import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Service to track widget rebuilds using Flutter's profiling APIs
/// This uses the official Flutter Timeline API for accurate measurements
class RebuildTrackerService {
  static final RebuildTrackerService _instance =
      RebuildTrackerService._internal();
  factory RebuildTrackerService() => _instance;
  RebuildTrackerService._internal();

  final Map<String, int> _buildCounts = {};
  final Map<String, DateTime> _lastBuildTime = {};
  final Map<String, List<Duration>> _buildDurations = {};
  final StreamController<Map<String, dynamic>> _metricsController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get metricsStream => _metricsController.stream;

  // Add tracking state
  bool _isTracking = false;
  String? _currentScreen;
  DateTime? _trackingStartTime;

  bool get isTracking => _isTracking;
  String? get currentScreen => _currentScreen;

  /// Start tracking rebuilds for a specific screen
  void startTracking(String screenName) {
    debugPrint('🔍 Starting rebuild tracking for: $screenName');

    _currentScreen = screenName;
    _trackingStartTime = DateTime.now();
    _isTracking = true;
    reset(); // Clear previous data

    if (kDebugMode) {
      debugPrintRebuildDirtyWidgets = false; // We have our own tracking
    }
  }

  /// Stop tracking and return results
  Map<String, int> stopTracking() {
    if (!_isTracking) return {};

    debugPrint('🔍 Stopping rebuild tracking for: $_currentScreen');
    _isTracking = false;

    final results = Map<String, int>.from(_buildCounts);
    final totalRebuilds = results.values.fold(0, (sum, count) => sum + count);
    final duration =
        DateTime.now().difference(_trackingStartTime ?? DateTime.now());

    debugPrint(
        '🔍 Total rebuilds tracked: $totalRebuilds in ${duration.inSeconds}s');
    debugPrint('🔍 Rebuild breakdown: $results');

    _currentScreen = null;
    _trackingStartTime = null;

    return results;
  }

  /// Track a widget build
  void trackBuild(String widgetName, {VoidCallback? onBuild}) {
    final startTime = DateTime.now();

    // Use Timeline.startSync for profiler integration
    if (kProfileMode || kDebugMode) {
      developer.Timeline.startSync('Build: $widgetName');
    }

    // Execute the build callback if provided
    onBuild?.call();

    // End timeline event
    if (kProfileMode || kDebugMode) {
      developer.Timeline.finishSync();
    }

    final endTime = DateTime.now();
    final duration = endTime.difference(startTime);

    // Update metrics
    _buildCounts[widgetName] = (_buildCounts[widgetName] ?? 0) + 1;
    _lastBuildTime[widgetName] = endTime;

    if (!_buildDurations.containsKey(widgetName)) {
      _buildDurations[widgetName] = [];
    }
    _buildDurations[widgetName]!.add(duration);

    // Keep only last 100 durations
    if (_buildDurations[widgetName]!.length > 100) {
      _buildDurations[widgetName]!.removeAt(0);
    }

    // Emit metrics
    _emitMetrics();
  }

  /// Track a specific operation
  void trackOperation(String operationName, VoidCallback operation) {
    if (kProfileMode || kDebugMode) {
      developer.Timeline.startSync(operationName);
    }

    operation();

    if (kProfileMode || kDebugMode) {
      developer.Timeline.finishSync();
    }
  }

  void _emitMetrics() {
    final metrics = <String, dynamic>{
      'buildCounts': Map<String, int>.from(_buildCounts),
      'totalBuilds':
          _buildCounts.values.fold<int>(0, (sum, count) => sum + count),
      'averageDurations': _buildDurations.map((key, durations) {
        if (durations.isEmpty) return MapEntry(key, Duration.zero);
        final total =
            durations.fold<int>(0, (sum, d) => sum + d.inMicroseconds);
        return MapEntry(key, Duration(microseconds: total ~/ durations.length));
      }),
      'lastBuildTimes': Map<String, DateTime>.from(_lastBuildTime),
    };

    if (!_metricsController.isClosed) {
      _metricsController.add(metrics);
    }
  }

  /// Get current metrics snapshot
  Map<String, dynamic> getMetrics() {
    return {
      'buildCounts': Map<String, int>.from(_buildCounts),
      'totalBuilds':
          _buildCounts.values.fold<int>(0, (sum, count) => sum + count),
      'averageDurations': _buildDurations.map((key, durations) {
        if (durations.isEmpty) return MapEntry(key, Duration.zero);
        final total =
            durations.fold<int>(0, (sum, d) => sum + d.inMicroseconds);
        return MapEntry(key, Duration(microseconds: total ~/ durations.length));
      }),
    };
  }

  /// Reset all tracking data
  void reset() {
    _buildCounts.clear();
    _lastBuildTime.clear();
    _buildDurations.clear();
    _emitMetrics();
  }

  /// Get build count for a specific widget
  int getBuildCount(String widgetName) {
    return _buildCounts[widgetName] ?? 0;
  }

  /// Get average build duration for a widget
  Duration getAverageDuration(String widgetName) {
    final durations = _buildDurations[widgetName];
    if (durations == null || durations.isEmpty) return Duration.zero;

    final total = durations.fold<int>(0, (sum, d) => sum + d.inMicroseconds);
    return Duration(microseconds: total ~/ durations.length);
  }

  void dispose() {
    _metricsController.close();
  }
}
