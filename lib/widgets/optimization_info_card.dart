import 'package:flutter/material.dart';

/// Reusable card component to display optimization information
/// Can be configured with different colors and messages
class OptimizationInfoCard extends StatelessWidget {
  final String title;
  final List<String> features;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  final IconData icon;

  const OptimizationInfoCard({
    super.key,
    required this.title,
    required this.features,
    this.backgroundColor = Colors.white,
    this.iconColor = Colors.blue,
    this.textColor = Colors.black87,
    this.icon = Icons.info_outline,
  });

  /// Factory constructor for optimized state management card
  factory OptimizationInfoCard.optimized() {
    return OptimizationInfoCard(
      title: 'Efficient State Management',
      features: const [
        'Provider with Selector for granular rebuilds',
        'Only changed items rebuild',
        'Filter changes don\'t rebuild items',
        '95%+ less rebuilds!',
      ],
      backgroundColor: Colors.green.shade50,
      iconColor: Colors.green.shade700,
      textColor: Colors.green.shade900,
      icon: Icons.check_circle,
    );
  }

  /// Factory constructor for non-optimized state management card
  factory OptimizationInfoCard.nonOptimized() {
    return OptimizationInfoCard(
      title: 'Inefficient State Management',
      features: const [
        'Global setState() rebuilds ALL 1000+ widgets',
        'Tapping like on ONE item rebuilds EVERYTHING',
        'Changing filter rebuilds ENTIRE list',
        'No selective rebuilding',
      ],
      backgroundColor: Colors.red.shade50,
      iconColor: Colors.red.shade700,
      textColor: Colors.red.shade900,
      icon: Icons.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
