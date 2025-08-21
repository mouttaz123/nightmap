import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Preview card that appears when venue marker is tapped
/// Shows essential venue information with quick actions
class VenuePreviewCard extends StatelessWidget {
  const VenuePreviewCard({
    super.key,
    required this.venue,
    this.onTap,
    this.onFavorite,
  });

  final Map<String, dynamic> venue;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 85.w,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(3.w),
            child: Row(
              children: [
                _buildVenueImage(),
                SizedBox(width: 3.w),
                Expanded(
                  child: _buildVenueInfo(context),
                ),
                _buildActionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVenueImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CustomImageWidget(
        imageUrl: venue['image'] as String? ?? '',
        width: 15.w,
        height: 15.w,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildVenueInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          venue['name'] as String? ?? 'Unknown Venue',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 0.5.h),
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: _getCrowdLevelColor().withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getCrowdLevelText(),
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: _getCrowdLevelColor(),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            CustomIconWidget(
              iconName: 'location_on',
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
              size: 12,
            ),
            SizedBox(width: 1.w),
            Text(
              '${venue['distance'] ?? '0.0'} km',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onFavorite,
          icon: CustomIconWidget(
            iconName: (venue['isFavorite'] as bool? ?? false)
                ? 'favorite'
                : 'favorite_border',
            color: (venue['isFavorite'] as bool? ?? false)
                ? AppTheme.lightTheme.colorScheme.secondary
                : AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
            size: 20,
          ),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          padding: EdgeInsets.zero,
        ),
        IconButton(
          onPressed: onTap,
          icon: CustomIconWidget(
            iconName: 'arrow_forward_ios',
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.6),
            size: 16,
          ),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Color _getCrowdLevelColor() {
    final crowdLevel = venue['crowdLevel'] as String? ?? 'unknown';
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return const Color(0xFF4CAF50);
      case 'moderate':
        return const Color(0xFFFF9800);
      case 'busy':
        return const Color(0xFFF44336);
      case 'at_capacity':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF757575);
    }
  }

  String _getCrowdLevelText() {
    final crowdLevel = venue['crowdLevel'] as String? ?? 'unknown';
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return 'Quiet';
      case 'moderate':
        return 'Moderate';
      case 'busy':
        return 'Busy';
      case 'at_capacity':
        return 'Full';
      default:
        return 'Unknown';
    }
  }
}
