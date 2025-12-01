import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';

/// Service for running heavy computations in isolates (background threads)
/// This prevents blocking the main UI thread
class ComputationIsolateService {
  static final ComputationIsolateService _instance =
      ComputationIsolateService._internal();
  factory ComputationIsolateService() => _instance;
  ComputationIsolateService._internal();

  // Cache for isolate results
  final Map<String, double> _cache = {};

  // Pool of isolates for heavy work
  SendPort? _isolatePort;
  Isolate? _isolate;
  bool _isInitialized = false;
  final _responseController = StreamController<ComputationResult>.broadcast();

  Stream<ComputationResult> get results => _responseController.stream;

  /// Initialize the isolate worker
  Future<void> initialize() async {
    if (_isInitialized) return;

    final receivePort = ReceivePort();

    // Spawn isolate
    _isolate = await Isolate.spawn(
      _isolateWorker,
      receivePort.sendPort,
    );

    // Listen for responses
    await for (final message in receivePort) {
      if (message is SendPort) {
        _isolatePort = message;
        _isInitialized = true;
        debugPrint('✅ Computation isolate initialized');
        break;
      }
    }

    // Listen for computation results
    receivePort.listen((message) {
      if (message is ComputationResult) {
        _cache[message.id] = message.result;
        _responseController.add(message);
      }
    });
  }

  /// Static worker function that runs in isolate
  static void _isolateWorker(SendPort sendPort) {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    receivePort.listen((message) {
      if (message is ComputationRequest) {
        // Perform heavy computation in isolate (background thread)
        final result = _performHeavyComputation(message.value);

        // Send result back to main thread
        sendPort.send(ComputationResult(
          id: message.id,
          result: result,
        ));
      }
    });
  }

  /// Heavy computation that runs in isolate
  static double _performHeavyComputation(double value) {
    var result = value;

    // Simulate heavy computation
    for (var i = 0; i < 1000; i++) {
      result = math.sin(result * math.pi) * 0.5 + 0.5;
    }

    // Additional expensive operations
    for (var i = 0; i < 500; i++) {
      result = math.sqrt(result.abs()) * 0.8 + 0.2;
    }

    return result;
  }

  /// Request computation (non-blocking)
  Future<double> computeAsync(String id, double value) async {
    // Check cache first
    if (_cache.containsKey(id)) {
      return _cache[id]!;
    }

    if (!_isInitialized) {
      await initialize();
    }

    // Send request to isolate
    _isolatePort?.send(ComputationRequest(id: id, value: value));

    // Wait for result
    final result = await results.firstWhere((r) => r.id == id);
    return result.result;
  }

  /// Compute using Flutter's compute() function (simpler alternative)
  Future<double> computeWithFlutterCompute(double value) async {
    return await compute(_performHeavyComputation, value);
  }

  /// Get cached result (synchronous)
  double? getCached(String id) {
    return _cache[id];
  }

  /// Clear cache
  void clearCache() {
    _cache.clear();
  }

  /// Dispose isolate
  void dispose() {
    _isolate?.kill(priority: Isolate.immediate);
    _isInitialized = false;
    _responseController.close();
    debugPrint('🔴 Computation isolate disposed');
  }
}

/// Request message for isolate
class ComputationRequest {
  final String id;
  final double value;

  ComputationRequest({
    required this.id,
    required this.value,
  });
}

/// Result message from isolate
class ComputationResult {
  final String id;
  final double result;

  ComputationResult({
    required this.id,
    required this.result,
  });
}
