import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/comparison/comparison_dashboard.dart';
import 'screens/non_optimized/heavy_list_screen.dart';
import 'screens/optimized/optimized_list_screen.dart';
import 'screens/non_optimized/heavy_image_list_screen.dart';
import 'screens/optimized/optimized_image_list_screen.dart';
import 'screens/non_optimized/inefficient_state_screen.dart';
import 'screens/optimized/efficient_state_screen.dart';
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
          '/list-optimized': (context) => const OptimizedListScreen(),
          '/image-non-optimized': (context) => const HeavyImageListScreen(),
          '/image-optimized': (context) => const OptimizedImageListScreen(),
          '/state-non-optimized': (context) => const InefficientStateScreen(),
          '/state-optimized': (context) => const EfficientStateScreen(),
        },
      ),
    );
  }
}
