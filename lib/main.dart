import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/comparison/comparison_dashboard.dart';
import 'screens/non_optimized/heavy_list_screen.dart';
import 'screens/non_optimized/eager_loading_screen.dart';
import 'screens/optimized/lazy_loading_screen.dart';
import 'screens/non_optimized/heavy_image_list_screen.dart';
import 'screens/optimized/optimized_image_list_screen.dart';
import 'screens/non_optimized/inefficient_state_screen.dart';
import 'screens/optimized/efficient_state_screen.dart';
import 'screens/non_optimized/janky_animation_screen.dart';
import 'screens/optimized/smooth_animation_screen.dart';
import 'screens/optimized/isolate_optimized_animation_screen.dart';
import 'screens/non_optimized/blocking_computation_screen.dart' as blocking;
import 'screens/optimized/optimized_computation_screen.dart' as optimized;
import 'screens/non_optimized/memory_leak_screen.dart' as memory_leak;
import 'screens/optimized/optimized_memory_screen.dart' as optimized_memory;
import 'screens/non_optimized/uncached_image_screen.dart';
import 'screens/optimized/cached_image_screen.dart';
import 'services/performance_monitor_service.dart';
import 'providers/items_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PerformanceMonitorService>(
          create: (_) => PerformanceMonitorService(),
        ),
        ChangeNotifierProvider<ItemsProvider>(
          create: (_) => ItemsProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Mobile Optimization Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/comparison': (context) => const ComparisonDashboard(),
          '/list-non-optimized': (context) => const HeavyListScreen(),
          '/list-eager-non-optimized': (context) => const EagerLoadingScreen(),
          '/list-lazy-optimized': (context) => const LazyLoadingScreen(),
          '/image-non-optimized': (context) => const HeavyImageListScreen(),
          '/image-optimized': (context) => const OptimizedImageListScreen(),
          '/state-non-optimized': (context) => const InefficientStateScreen(),
          '/state-optimized': (context) => const EfficientStateScreen(),
          '/animation-non-optimized': (context) => const JankyAnimationScreen(),
          '/animation-optimized': (context) => const SmoothAnimationScreen(),
          '/animation-isolate-optimized': (context) =>
              const IsolateOptimizedAnimationScreen(),
          '/computation-blocking': (context) =>
              const blocking.BlockingComputationScreen(),
          '/computation-optimized': (context) =>
              const optimized.OptimizedComputationScreen(),
          '/memory-non-optimized': (context) =>
              const memory_leak.MemoryLeakScreen(),
          '/memory-optimized': (context) =>
              const optimized_memory.OptimizedMemoryScreen(),
          '/image-cache-non-optimized': (context) =>
              const UncachedImageScreen(),
          '/image-cache-optimized': (context) => const CachedImageScreen(),
        },
      ),
    );
  }
}
