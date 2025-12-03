import 'package:flutter/material.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Categories for different optimization techniques
enum OptimizationCategory {
  listRendering('List Rendering', 'Lazy vs Eager loading'),
  imageCaching('Image Caching', 'Network image caching strategies'),
  networkCalls('Network Calls', 'API request optimization'),
  memoryManagement('Memory Management', 'Memory leak prevention'),
  stateManagement('State Management', 'Efficient state updates'),
  animations('Animations', 'Smooth animation performance'),
  buildOptimization('Build Optimization', 'Widget rebuild optimization'),
  asyncIsolate('Isolate & Async', 'Blocking vs Non-blocking computations');

  final String title;
  final String description;

  const OptimizationCategory(this.title, this.description);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _deviceInfo = 'Loading...';
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final packageInfo = await PackageInfo.fromPlatform();

      String info = '';
      if (Theme.of(context).platform == TargetPlatform.android) {
        final androidInfo = await deviceInfo.androidInfo;
        info = '${androidInfo.brand} ${androidInfo.model}\n'
            'Android ${androidInfo.version.release}\n'
            'SDK ${androidInfo.version.sdkInt}';
      } else if (Theme.of(context).platform == TargetPlatform.iOS) {
        final iosInfo = await deviceInfo.iosInfo;
        info = '${iosInfo.name}\n'
            '${iosInfo.systemName} ${iosInfo.systemVersion}\n'
            '${iosInfo.model}';
      } else {
        info = 'Desktop/Web Platform';
      }

      setState(() {
        _deviceInfo = info;
        _appVersion = 'v${packageInfo.version}';
      });
    } catch (e) {
      setState(() {
        _deviceInfo = 'Error loading device info';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Optimization Demo'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDeviceInfoCard(),
            const SizedBox(height: 24),
            _buildHeaderSection(),
            const SizedBox(height: 16),
            ...OptimizationCategory.values.map((category) {
              return _buildCategoryCard(category);
            }),
            const SizedBox(height: 16),
            _buildComparisonDashboardCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.phone_android, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Device Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  _appVersion,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _deviceInfo,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Optimization Techniques',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Compare optimized vs non-optimized implementations with real-time metrics',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(OptimizationCategory category) {
    IconData icon;
    Color color;

    switch (category) {
      case OptimizationCategory.listRendering:
        icon = Icons.list;
        color = Colors.blue;
        break;
      case OptimizationCategory.imageCaching:
        icon = Icons.cached;
        color = Colors.teal;
        break;
      case OptimizationCategory.networkCalls:
        icon = Icons.cloud;
        color = Colors.orange;
        break;
      case OptimizationCategory.memoryManagement:
        icon = Icons.memory;
        color = Colors.purple;
        break;
      case OptimizationCategory.stateManagement:
        icon = Icons.settings_backup_restore;
        color = Colors.teal;
        break;
      case OptimizationCategory.animations:
        icon = Icons.animation;
        color = Colors.pink;
        break;
      case OptimizationCategory.buildOptimization:
        icon = Icons.build;
        color = Colors.indigo;
        break;
      case OptimizationCategory.asyncIsolate:
        icon = Icons.workspaces;
        color = Colors.red;
        break;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _navigateToCategory(category),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonDashboardCard() {
    return Card(
      elevation: 3,
      color: Colors.blue[50],
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/comparison');
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.analytics,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'View Comparison Dashboard',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'See all metrics and performance comparisons',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, color: Colors.blue, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCategory(OptimizationCategory category) {
    // Show dialog to choose between optimized and non-optimized
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category.title),
        content: const Text('Choose which version to view:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToDemo(category, false);
            },
            child: const Text('Non-Optimized'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToDemo(category, true);
            },
            child: const Text('Optimized'),
          ),
          // Add isolate option for animations
          if (category == OptimizationCategory.animations)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/animation-isolate-optimized');
              },
              child: const Text('With Isolates'),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToBothVersions(category);
            },
            child: const Text('Compare Both'),
          ),
        ],
      ),
    );
  }

  void _navigateToDemo(OptimizationCategory category, bool isOptimized) {
    String route = '';
    switch (category) {
      case OptimizationCategory.listRendering:
        route =
            isOptimized ? '/list-lazy-optimized' : '/list-eager-non-optimized';
        break;
      case OptimizationCategory.imageCaching:
        route = isOptimized
            ? '/image-cache-optimized'
            : '/image-cache-non-optimized';
        break;
      case OptimizationCategory.networkCalls:
        route = isOptimized ? '/network-optimized' : '/network-non-optimized';
        break;
      case OptimizationCategory.memoryManagement:
        route = isOptimized ? '/memory-optimized' : '/memory-non-optimized';
        break;
      case OptimizationCategory.stateManagement:
        route = isOptimized ? '/state-optimized' : '/state-non-optimized';
        break;
      case OptimizationCategory.animations:
        route =
            isOptimized ? '/animation-optimized' : '/animation-non-optimized';
        break;
      case OptimizationCategory.buildOptimization:
        route = isOptimized ? '/build-optimized' : '/build-non-optimized';
        break;
      case OptimizationCategory.asyncIsolate:
        route =
            isOptimized ? '/computation-optimized' : '/computation-blocking';
        break;
    }

    if (route.isNotEmpty) {
      Navigator.pushNamed(context, route);
    }
  }

  void _navigateToBothVersions(OptimizationCategory category) {
    // Navigate to comparison view for this category
    Navigator.pushNamed(
      context,
      '/category-comparison',
      arguments: category,
    );
  }
}
