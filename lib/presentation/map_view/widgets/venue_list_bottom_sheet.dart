import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Bottom sheet displaying list of nearby venues
/// Synchronized with map viewport and provides detailed venue information
class VenueListBottomSheet extends StatefulWidget {
  const VenueListBottomSheet({
    super.key,
    required this.venues,
    this.onVenueTap,
    this.onFavoriteTap,
  });

  final List<Map<String, dynamic>> venues;
  final Function(Map<String, dynamic>)? onVenueTap;
  final Function(Map<String, dynamic>)? onFavoriteTap;

  @override
  State<VenueListBottomSheet> createState() => _VenueListBottomSheetState();
}

class _VenueListBottomSheetState extends State<VenueListBottomSheet> {
  final DraggableScrollableController _controller =
      DraggableScrollableController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _controller,
      initialChildSize: 0.3,
      minChildSize: 0.1,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildHandle(),
              _buildHeader(),
              Expanded(
                child: _buildVenueList(scrollController),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandle() {
    return Container(
      margin: EdgeInsets.only(top: 1.h),
      width: 10.w,
      height: 0.5.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          Text(
            'Nearby Venues',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.secondary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.venues.length} found',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueList(ScrollController scrollController) {
    if (widget.venues.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      controller: scrollController,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      itemCount: widget.venues.length,
      separatorBuilder: (context, index) => SizedBox(height: 1.h),
      itemBuilder: (context, index) {
        final venue = widget.venues[index];
        return _buildVenueCard(venue);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'location_off',
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.4),
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'No venues found in this area',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Try zooming out or moving the map',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueCard(Map<String, dynamic> venue) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => widget.onVenueTap?.call(venue),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(3.w),
          child: Row(
            children: [
              _buildVenueImage(venue),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildVenueDetails(venue),
              ),
              _buildVenueActions(venue),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVenueImage(Map<String, dynamic> venue) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CustomImageWidget(
        imageUrl: venue['image'] as String? ?? '',
        width: 20.w,
        height: 20.w,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildVenueDetails(Map<String, dynamic> venue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        Text(
          venue['type'] as String? ?? 'Venue',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            _buildCrowdIndicator(venue),
            SizedBox(width: 3.w),
            CustomIconWidget(
              iconName: 'location_on',
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
              size: 14,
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
        if (venue['waitTime'] != null) ...[
          SizedBox(height: 0.5.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'schedule',
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
                size: 14,
              ),
              SizedBox(width: 1.w),
              Text(
                '${venue['waitTime']} min wait',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCrowdIndicator(Map<String, dynamic> venue) {
    final crowdLevel = venue['crowdLevel'] as String? ?? 'unknown';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: _getCrowdLevelColor(crowdLevel).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _getCrowdLevelText(crowdLevel),
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: _getCrowdLevelColor(crowdLevel),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildVenueActions(Map<String, dynamic> venue) {
    return IconButton(
      onPressed: () => widget.onFavoriteTap?.call(venue),
      icon: CustomIconWidget(
        iconName: (venue['isFavorite'] as bool? ?? false)
            ? 'favorite'
            : 'favorite_border',
        color: (venue['isFavorite'] as bool? ?? false)
            ? AppTheme.lightTheme.colorScheme.secondary
            : AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.6),
        size: 20,
      ),
    );
  }

  Color _getCrowdLevelColor(String crowdLevel) {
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

  String _getCrowdLevelText(String crowdLevel) {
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
