/// Model for tracking performance metrics
class PerformanceMetrics {
  final String screenName;
  final DateTime timestamp;
  final double fps;
  final double memoryUsageMB;
  final double cpuUsagePercent;
  final int frameCount;
  final int jankCount;
  final double buildTimeMs;
  final double rasterTimeMs;
  final Map<String, dynamic>? additionalMetrics;

  const PerformanceMetrics({
    required this.screenName,
    required this.timestamp,
    required this.fps,
    required this.memoryUsageMB,
    required this.cpuUsagePercent,
    required this.frameCount,
    required this.jankCount,
    required this.buildTimeMs,
    required this.rasterTimeMs,
    this.additionalMetrics,
  });

  // Calculate performance score (0-100)
  double get performanceScore {
    double fpsScore = (fps / 60.0) * 40; // 40 points max
    double memoryScore =
        (1 - (memoryUsageMB / 512.0).clamp(0, 1)) * 20; // 20 points max
    double cpuScore = (1 - (cpuUsagePercent / 100.0)) * 20; // 20 points max
    double jankScore =
        (1 - (jankCount / frameCount).clamp(0, 1)) * 20; // 20 points max

    return (fpsScore + memoryScore + cpuScore + jankScore).clamp(0, 100);
  }

  Map<String, dynamic> toJson() {
    return {
      'screenName': screenName,
      'timestamp': timestamp.toIso8601String(),
      'fps': fps,
      'memoryUsageMB': memoryUsageMB,
      'cpuUsagePercent': cpuUsagePercent,
      'frameCount': frameCount,
      'jankCount': jankCount,
      'buildTimeMs': buildTimeMs,
      'rasterTimeMs': rasterTimeMs,
      'performanceScore': performanceScore,
      'additionalMetrics': additionalMetrics,
    };
  }

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      screenName: json['screenName'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      fps: (json['fps'] as num).toDouble(),
      memoryUsageMB: (json['memoryUsageMB'] as num).toDouble(),
      cpuUsagePercent: (json['cpuUsagePercent'] as num).toDouble(),
      frameCount: json['frameCount'] as int,
      jankCount: json['jankCount'] as int,
      buildTimeMs: (json['buildTimeMs'] as num).toDouble(),
      rasterTimeMs: (json['rasterTimeMs'] as num).toDouble(),
      additionalMetrics: json['additionalMetrics'] as Map<String, dynamic>?,
    );
  }

  PerformanceMetrics copyWith({
    String? screenName,
    DateTime? timestamp,
    double? fps,
    double? memoryUsageMB,
    double? cpuUsagePercent,
    int? frameCount,
    int? jankCount,
    double? buildTimeMs,
    double? rasterTimeMs,
    Map<String, dynamic>? additionalMetrics,
  }) {
    return PerformanceMetrics(
      screenName: screenName ?? this.screenName,
      timestamp: timestamp ?? this.timestamp,
      fps: fps ?? this.fps,
      memoryUsageMB: memoryUsageMB ?? this.memoryUsageMB,
      cpuUsagePercent: cpuUsagePercent ?? this.cpuUsagePercent,
      frameCount: frameCount ?? this.frameCount,
      jankCount: jankCount ?? this.jankCount,
      buildTimeMs: buildTimeMs ?? this.buildTimeMs,
      rasterTimeMs: rasterTimeMs ?? this.rasterTimeMs,
      additionalMetrics: additionalMetrics ?? this.additionalMetrics,
    );
  }

  @override
  String toString() {
    return 'PerformanceMetrics(screen: $screenName, fps: ${fps.toStringAsFixed(1)}, '
        'memory: ${memoryUsageMB.toStringAsFixed(1)}MB, cpu: ${cpuUsagePercent.toStringAsFixed(1)}%, '
        'score: ${performanceScore.toStringAsFixed(1)})';
  }
}

/// Comparison between optimized and non-optimized metrics
class MetricsComparison {
  final PerformanceMetrics nonOptimized;
  final PerformanceMetrics optimized;

  const MetricsComparison({
    required this.nonOptimized,
    required this.optimized,
  });

  double get fpsImprovement =>
      ((optimized.fps - nonOptimized.fps) / nonOptimized.fps) * 100;
  double get memoryImprovement =>
      ((nonOptimized.memoryUsageMB - optimized.memoryUsageMB) /
          nonOptimized.memoryUsageMB) *
      100;
  double get cpuImprovement =>
      ((nonOptimized.cpuUsagePercent - optimized.cpuUsagePercent) /
          nonOptimized.cpuUsagePercent) *
      100;
  double get jankReduction =>
      ((nonOptimized.jankCount - optimized.jankCount) /
          nonOptimized.jankCount.toDouble()) *
      100;
  double get overallImprovement =>
      ((optimized.performanceScore - nonOptimized.performanceScore) /
          nonOptimized.performanceScore) *
      100;

  Map<String, dynamic> toJson() {
    return {
      'nonOptimized': nonOptimized.toJson(),
      'optimized': optimized.toJson(),
      'improvements': {
        'fps': fpsImprovement,
        'memory': memoryImprovement,
        'cpu': cpuImprovement,
        'jankReduction': jankReduction,
        'overall': overallImprovement,
      },
    };
  }

  @override
  String toString() {
    return 'MetricsComparison:\n'
        '  FPS: ${fpsImprovement.toStringAsFixed(1)}% improvement\n'
        '  Memory: ${memoryImprovement.toStringAsFixed(1)}% reduction\n'
        '  CPU: ${cpuImprovement.toStringAsFixed(1)}% reduction\n'
        '  Jank: ${jankReduction.toStringAsFixed(1)}% reduction\n'
        '  Overall: ${overallImprovement.toStringAsFixed(1)}% improvement';
  }
}
