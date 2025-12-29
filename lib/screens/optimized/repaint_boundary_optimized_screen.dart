import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:math' as math;
import '../../widgets/optimization_info_card.dart';

/// Optimized RepaintBoundary screen
/// Demonstrates efficient repaints with RepaintBoundary
/// - Only rotating icons repaint, list items stay isolated
/// - Efficient rendering with repaint region isolation
class RepaintBoundaryOptimizedScreen extends StatefulWidget {
  const RepaintBoundaryOptimizedScreen({super.key});

  @override
  State<RepaintBoundaryOptimizedScreen> createState() =>
      _RepaintBoundaryOptimizedScreenState();
}

class _RepaintBoundaryOptimizedScreenState
    extends State<RepaintBoundaryOptimizedScreen> {
  int _totalRepaints = 0;
  final Map<int, int> _itemRepaints = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('✅ WITH RepaintBoundary'),
        backgroundColor: Colors.green[900],
        elevation: 0,
      ),
      body: Column(
        children: [
          const OptimizationInfoCard(
            title: '✅ With RepaintBoundary',
            features: [
              'Only rotating icons repaint',
              'List items are isolated',
              'Efficient rendering',
              'Minimal CPU/GPU usage',
            ],
            backgroundColor: Color(0xFFE8F5E9),
            iconColor: Colors.green,
            textColor: Colors.black87,
            icon: Icons.check_circle,
          ),
          Container(
            color: Colors.green[800],
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            child: Column(
              children: [
                Text(
                  'Total Repaints: $_totalRepaints',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '✅ Only icons repaint - list items stay isolated!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 20,
              itemBuilder: (context, index) {
                return RepaintTrackingListTile(
                  index: index,
                  onRepaint: () {
                    setState(() {
                      _totalRepaints++;
                      _itemRepaints[index] = (_itemRepaints[index] ?? 0) + 1;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// List tile with rotating icon - WITH RepaintBoundary
class RepaintTrackingListTile extends StatefulWidget {
  final int index;
  final VoidCallback onRepaint;

  const RepaintTrackingListTile({
    required this.index,
    required this.onRepaint,
    super.key,
  });

  @override
  State<RepaintTrackingListTile> createState() =>
      _RepaintTrackingListTileState();
}

class _RepaintTrackingListTileState extends State<RepaintTrackingListTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _repaintCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Track initial repaint only
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onRepaint();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onRepaint() {
    if (mounted) {
      setState(() {
        _repaintCount++;
      });
      widget.onRepaint();
    }
  }

  @override
  Widget build(BuildContext context) {
    // List tile itself is stable - won't repaint thanks to RepaintBoundary
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.green.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: ListTile(
        title: Text(
          'Item ${widget.index}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Repaints: $_repaintCount',
          style: TextStyle(
            color: Colors.green[300],
            fontSize: 12,
          ),
        ),
        trailing: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.rotate(
                angle: _controller.value * 2 * math.pi,
                child: const Icon(
                  Icons.refresh,
                  size: 30,
                  color: Colors.green,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
