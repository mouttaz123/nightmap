import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Custom venue marker widget for map display
/// Shows venue type icon with crowd level indicator
class VenueMarkerWidget extends StatelessWidget {
  const VenueMarkerWidget({
    super.key,
    required this.venueType,
    required this.crowdLevel,
    this.size = 40.0,
    this.onTap,
  });

  final String venueType;
  final String crowdLevel;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _getCrowdLevelColor(),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: _getVenueIcon(),
            color: Colors.white,
            size: size * 0.5,
          ),
        ),
      ),
    );
  }

  Color _getCrowdLevelColor() {
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return const Color(0xFF4CAF50); // Green
      case 'moderate':
        return const Color(0xFFFF9800); // Orange
      case 'busy':
        return const Color(0xFFF44336); // Red
      case 'at_capacity':
        return const Color(0xFF9C27B0); // Purple
      default:
        return const Color(0xFF757575); // Gray
    }
  }

  String _getVenueIcon() {
    switch (venueType.toLowerCase()) {
      case 'bar':
        return 'local_bar';
      case 'club':
        return 'nightlife';
      case 'restaurant':
        return 'restaurant';
      case 'lounge':
        return 'weekend';
      default:
        return 'place';
    }
  }
}
