/// Model for benchmark test results
class BenchmarkResult {
  final String testName;
  final String category;
  final DateTime timestamp;
  final Duration duration;
  final Map<String, double> metrics;
  final bool isOptimized;
  final String? description;

  const BenchmarkResult({
    required this.testName,
    required this.category,
    required this.timestamp,
    required this.duration,
    required this.metrics,
    required this.isOptimized,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'testName': testName,
      'category': category,
      'timestamp': timestamp.toIso8601String(),
      'durationMs': duration.inMilliseconds,
      'metrics': metrics,
      'isOptimized': isOptimized,
      'description': description,
    };
  }

  factory BenchmarkResult.fromJson(Map<String, dynamic> json) {
    return BenchmarkResult(
      testName: json['testName'] as String,
      category: json['category'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      duration: Duration(milliseconds: json['durationMs'] as int),
      metrics: Map<String, double>.from(json['metrics'] as Map),
      isOptimized: json['isOptimized'] as bool,
      description: json['description'] as String?,
    );
  }
}

/// Categories for different optimization techniques
enum OptimizationCategory {
  listRendering('List Rendering', 'ListView optimization techniques'),
  imageLoading('Image Loading', 'Image caching and compression'),
  networkCalls('Network Calls', 'API request optimization'),
  memoryManagement('Memory Management', 'Memory leak prevention'),
  stateManagement('State Management', 'Efficient state updates'),
  animations('Animations', 'Smooth animation performance'),
  buildOptimization('Build Optimization', 'Widget rebuild optimization');

  final String title;
  final String description;

  const OptimizationCategory(this.title, this.description);
}
