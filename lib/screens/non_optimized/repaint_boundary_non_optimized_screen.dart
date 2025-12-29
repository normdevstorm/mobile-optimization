import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:math' as math;
import '../../widgets/optimization_info_card.dart';

/// Non-optimized RepaintBoundary screen
/// Demonstrates inefficient repaints without RepaintBoundary
/// - Rotating icons cause entire list items to repaint
/// - No isolation of repaint regions
class RepaintBoundaryNonOptimizedScreen extends StatefulWidget {
  const RepaintBoundaryNonOptimizedScreen({super.key});

  @override
  State<RepaintBoundaryNonOptimizedScreen> createState() =>
      _RepaintBoundaryNonOptimizedScreenState();
}

class _RepaintBoundaryNonOptimizedScreenState
    extends State<RepaintBoundaryNonOptimizedScreen> {
  int _totalRepaints = 0;
  final Map<int, int> _itemRepaints = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('❌ WITHOUT RepaintBoundary'),
        backgroundColor: Colors.red[900],
        elevation: 0,
      ),
      body: Column(
        children: [
          const OptimizationInfoCard(
            title: '❌ Without RepaintBoundary',
            features: [
              'Each rotating icon causes entire list item to repaint',
              'No repaint region isolation',
              'Inefficient rendering',
              'High CPU/GPU usage',
            ],
            backgroundColor: Color(0xFFFFEBEE),
            iconColor: Colors.red,
            textColor: Colors.black87,
            icon: Icons.cancel,
          ),
          Container(
            color: Colors.red[800],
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
                  '⚠️ ALL list items repaint when icons rotate!',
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

/// List tile with rotating icon - NO RepaintBoundary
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
  bool _isFlashing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Track repaints
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onRepaint();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Track repaints on every rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onRepaint();
    });
  }

  void _onRepaint() {
    if (mounted) {
      setState(() {
        _repaintCount++;
        _isFlashing = true;
      });
      widget.onRepaint();
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          setState(() => _isFlashing = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _isFlashing
            ? Colors.red.withOpacity(0.2)
            : Colors.grey[800],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isFlashing ? Colors.red : Colors.transparent,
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
            color: Colors.red[300],
            fontSize: 12,
          ),
        ),
        trailing: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.rotate(
              angle: _controller.value * 2 * math.pi,
              child: const Icon(
                Icons.refresh,
                size: 30,
                color: Colors.red,
              ),
            );
          },
        ),
      ),
    );
  }
}
