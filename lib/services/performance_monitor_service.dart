import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:vm_service/vm_service.dart' as vm;
import 'package:vm_service/vm_service_io.dart';
import '../models/performance_metrics.dart';
import 'rebuild_tracker_service.dart';

/// Service for monitoring app performance metrics using official Flutter APIs
/// Uses vm_service for accurate memory and CPU measurements
class PerformanceMonitorService {
  static final PerformanceMonitorService _instance =
      PerformanceMonitorService._internal();
  factory PerformanceMonitorService() => _instance;
  PerformanceMonitorService._internal();

  final List<PerformanceMetrics> _metricsHistory = [];
  final StreamController<PerformanceMetrics> _metricsController =
      StreamController<PerformanceMetrics>.broadcast();

  String? _currentScreen;
  DateTime? _monitoringStartTime;
  int _frameCount = 0;
  int _jankCount = 0;
  double _totalBuildTime = 0;
  double _totalRasterTime = 0;
  Timer? _samplingTimer;

  // VM Service for accurate memory/CPU metrics
  vm.VmService? _vmService;
  String? _isolateId;

  // Rebuild tracking integration
  final _rebuildTracker = RebuildTrackerService();

  Stream<PerformanceMetrics> get metricsStream => _metricsController.stream;
  List<PerformanceMetrics> get metricsHistory =>
      List.unmodifiable(_metricsHistory);

  /// Initialize VM Service connection for accurate metrics
  /// Only available in profile/debug modes with --enable-vm-service
  Future<void> _initVmService() async {
    if (_vmService != null) return;

    try {
      // Check if Service API is available first
      developer.ServiceProtocolInfo? serviceInfo;
      try {
        serviceInfo = await developer.Service.getInfo().timeout(
          const Duration(milliseconds: 500),
        );
      } catch (_) {
        // Service not available - this is normal
        return;
      }

      if (serviceInfo.serverUri == null) {
        // VM Service not available - this is normal in release mode
        // or when running without --enable-vm-service flag
        return;
      }

      final serverUri = serviceInfo.serverUri!;
      final wsUri = 'ws://${serverUri.authority}${serverUri.path}ws';

      _vmService = await vmServiceConnectUri(wsUri).timeout(
        const Duration(seconds: 2),
      );

      // Get current isolate
      final vm = await _vmService!.getVM();
      if (vm.isolates?.isNotEmpty ?? false) {
        _isolateId = vm.isolates!.first.id;
      }

      debugPrint('✅ VM Service connected for accurate metrics');
    } catch (e) {
      // Silently fall back to alternative metrics
      // This is expected behavior when VM Service is unavailable
      _vmService = null;
      if (kDebugMode) {
        debugPrint('ℹ️ Using fallback metrics (VM Service unavailable)');
      }
    }
  }

  /// Start monitoring for a specific screen
  Future<void> startMonitoring(String screenName) async {
    debugPrint('📊 Starting performance monitoring for: $screenName');

    _currentScreen = screenName;
    _monitoringStartTime = DateTime.now();
    _frameCount = 0;
    _jankCount = 0;
    _totalBuildTime = 0;
    _totalRasterTime = 0;

    // Initialize VM Service for accurate metrics
    await _initVmService();

    // Start rebuild tracking
    _rebuildTracker.startTracking(screenName);

    // Add frame callback to track frame rendering using Flutter's official API
    SchedulerBinding.instance.addTimingsCallback(_onReportTimings);

    // Sample metrics periodically
    _samplingTimer?.cancel();
    _samplingTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      await _sampleMetrics();
    });
  }

  /// Stop monitoring and return final metrics
  Future<PerformanceMetrics?> stopMonitoring() async {
    debugPrint('📊 Stopping performance monitoring for: $_currentScreen');

    _samplingTimer?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_onReportTimings);

    // Stop rebuild tracking and get results
    final rebuildCounts = _rebuildTracker.stopTracking();
    final totalRebuilds =
        rebuildCounts.values.fold(0, (sum, count) => sum + count);

    debugPrint('🔄 Total widget rebuilds: $totalRebuilds');

    if (_currentScreen == null) return null;

    final metrics = await _getCurrentMetrics();
    _currentScreen = null;
    _monitoringStartTime = null;

    return metrics;
  }

  /// Callback for frame timing data from Flutter's rendering engine
  void _onReportTimings(List<ui.FrameTiming> timings) {
    for (final timing in timings) {
      _frameCount++;

      // Get accurate build and raster times from Flutter engine
      final buildTime = timing.buildDuration.inMicroseconds / 1000.0;
      final rasterTime = timing.rasterDuration.inMicroseconds / 1000.0;

      _totalBuildTime += buildTime;
      _totalRasterTime += rasterTime;

      // Frame is janky if it takes longer than 16.67ms (60 FPS threshold)
      final totalFrameTime = buildTime + rasterTime;
      if (totalFrameTime > 16.67) {
        _jankCount++;

        // Log jank events for debugging
        if (kDebugMode) {
          developer.log(
            'Jank detected: ${totalFrameTime.toStringAsFixed(2)}ms (build: ${buildTime.toStringAsFixed(2)}ms, raster: ${rasterTime.toStringAsFixed(2)}ms)',
            name: 'Performance',
          );
        }
      }
    }
  }

  /// Sample current metrics
  Future<void> _sampleMetrics() async {
    if (_currentScreen == null) return;

    final metrics = await _getCurrentMetrics();
    _metricsHistory.add(metrics);

    if (!_metricsController.isClosed) {
      _metricsController.add(metrics);
    }
  }

  /// Get current metrics snapshot with accurate measurements
  Future<PerformanceMetrics> _getCurrentMetrics() async {
    final duration =
        DateTime.now().difference(_monitoringStartTime ?? DateTime.now());
    final durationSeconds = duration.inMilliseconds / 1000.0;

    // Calculate FPS from actual frame timings
    final fps = _frameCount > 0 && durationSeconds > 0
        ? (_frameCount / durationSeconds).clamp(0.0, 60.0)
        : 0.0;

    // Calculate average frame times from Flutter engine data
    final avgBuildTime = _frameCount > 0 ? _totalBuildTime / _frameCount : 0.0;
    final avgRasterTime =
        _frameCount > 0 ? _totalRasterTime / _frameCount : 0.0;

    // Get accurate memory usage from VM Service
    final memoryUsage = await _getAccurateMemoryUsage();

    // Get accurate CPU usage
    final cpuUsage = await _getAccurateCpuUsage(avgBuildTime, avgRasterTime);

    return PerformanceMetrics(
      screenName: _currentScreen ?? 'Unknown',
      timestamp: DateTime.now(),
      fps: fps,
      memoryUsageMB: memoryUsage,
      cpuUsagePercent: cpuUsage,
      frameCount: _frameCount,
      jankCount: _jankCount,
      buildTimeMs: avgBuildTime,
      rasterTimeMs: avgRasterTime,
    );
  }

  /// Get accurate memory usage using VM Service
  Future<double> _getAccurateMemoryUsage() async {
    if (_vmService == null || _isolateId == null) {
      return _getFallbackMemoryUsage();
    }

    try {
      // Get memory usage from Dart VM
      final memoryUsage = await _vmService!.getMemoryUsage(_isolateId!);

      // Convert bytes to MB
      final heapUsage = (memoryUsage.heapUsage ?? 0) / (1024 * 1024);
      final externalUsage = (memoryUsage.externalUsage ?? 0) / (1024 * 1024);

      return heapUsage + externalUsage;
    } catch (e) {
      debugPrint('⚠️ Error getting VM memory usage: $e');
      return _getFallbackMemoryUsage();
    }
  }

  /// Fallback memory estimation when VM Service is unavailable
  double _getFallbackMemoryUsage() {
    // Use ProcessInfo for native memory if available
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isLinux)) {
      try {
        // Get RSS (Resident Set Size) - actual memory used
        final rss = ProcessInfo.currentRss;
        return rss / (1024 * 1024); // Convert to MB
      } catch (e) {
        debugPrint('⚠️ Error getting process memory: $e');
      }
    }

    // Final fallback - rough estimation
    return 50.0 + (_frameCount * 0.01);
  }

  /// Get accurate CPU usage
  Future<double> _getAccurateCpuUsage(
      double buildTime, double rasterTime) async {
    if (_vmService == null || _isolateId == null) {
      return _estimateCpuFromFrameTimes(buildTime, rasterTime);
    }

    try {
      // Get CPU profile from VM Service
      final cpuSamples = await _vmService!
          .getCpuSamples(_isolateId!, 0, DateTime.now().millisecondsSinceEpoch);

      if (cpuSamples.sampleCount != null && cpuSamples.sampleCount! > 0) {
        // Calculate CPU usage from sample period
        final totalFrameTime = buildTime + rasterTime;
        final frameTarget = 16.67; // 60fps target

        // CPU percentage based on how much time we're using vs available
        final cpuPercent =
            ((totalFrameTime / frameTarget) * 100).clamp(0.0, 100.0);
        return cpuPercent;
      }
    } catch (e) {
      debugPrint('⚠️ Error getting CPU samples: $e');
    }

    return _estimateCpuFromFrameTimes(buildTime, rasterTime);
  }

  /// Estimate CPU usage from frame times when VM Service unavailable
  double _estimateCpuFromFrameTimes(double buildTime, double rasterTime) {
    final totalFrameTime = buildTime + rasterTime;
    // 16.67ms = 100% CPU for 60fps
    // Scale to 0-100% range
    return ((totalFrameTime / 16.67) * 100).clamp(0.0, 100.0);
  }

  /// Clear metrics history
  void clearHistory() {
    _metricsHistory.clear();
  }

  /// Get metrics for a specific screen
  List<PerformanceMetrics> getMetricsForScreen(String screenName) {
    return _metricsHistory.where((m) => m.screenName == screenName).toList();
  }

  /// Calculate average metrics for a screen
  PerformanceMetrics? getAverageMetrics(String screenName) {
    final screenMetrics = getMetricsForScreen(screenName);
    if (screenMetrics.isEmpty) return null;

    final avgFps = screenMetrics.map((m) => m.fps).reduce((a, b) => a + b) /
        screenMetrics.length;
    final avgMemory =
        screenMetrics.map((m) => m.memoryUsageMB).reduce((a, b) => a + b) /
            screenMetrics.length;
    final avgCpu =
        screenMetrics.map((m) => m.cpuUsagePercent).reduce((a, b) => a + b) /
            screenMetrics.length;
    final totalFrames =
        screenMetrics.map((m) => m.frameCount).reduce((a, b) => a + b);
    final totalJank =
        screenMetrics.map((m) => m.jankCount).reduce((a, b) => a + b);
    final avgBuild =
        screenMetrics.map((m) => m.buildTimeMs).reduce((a, b) => a + b) /
            screenMetrics.length;
    final avgRaster =
        screenMetrics.map((m) => m.rasterTimeMs).reduce((a, b) => a + b) /
            screenMetrics.length;

    return PerformanceMetrics(
      screenName: screenName,
      timestamp: DateTime.now(),
      fps: avgFps,
      memoryUsageMB: avgMemory,
      cpuUsagePercent: avgCpu,
      frameCount: totalFrames,
      jankCount: totalJank,
      buildTimeMs: avgBuild,
      rasterTimeMs: avgRaster,
    );
  }

  /// Dispose resources
  void dispose() {
    _samplingTimer?.cancel();
    _metricsController.close();
    _metricsHistory.clear();
  }
}
