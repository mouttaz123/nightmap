import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class FavoriteVenueCard extends StatelessWidget {
  final Map<String, dynamic> venue;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onShare;
  final VoidCallback? onDirections;

  const FavoriteVenueCard({
    super.key,
    required this.venue,
    this.onTap,
    this.onDelete,
    this.onShare,
    this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: Key('venue_${venue["id"]}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 4.w),
        decoration: BoxDecoration(
          color: AppTheme.errorLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: CustomIconWidget(
          iconName: 'delete',
          color: Colors.white,
          size: 6.w,
        ),
      ),
      onDismissed: (direction) {
        HapticFeedback.mediumImpact();
        onDelete?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${venue["name"]} removed from favorites'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // TODO: Implement undo functionality
              },
            ),
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap?.call();
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          _showContextMenu(context);
        },
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.1),
                offset: const Offset(0, 2),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                // Venue Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CustomImageWidget(
                    imageUrl: venue["image"] as String,
                    width: 15.w,
                    height: 15.w,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: 3.w),

                // Venue Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              venue["name"] as String,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildCrowdIndicator(context),
                        ],
                      ),
                      SizedBox(height: 0.5.h),
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'location_on',
                            color: theme.textTheme.bodySmall?.color,
                            size: 4.w,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            '${venue["distance"]} away',
                            style: theme.textTheme.bodySmall,
                          ),
                          SizedBox(width: 3.w),
                          Container(
                            width: 1,
                            height: 3.w,
                            color: colorScheme.outline,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            venue["status"] as String,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _getStatusColor(venue["status"] as String),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        'Last visited: ${venue["lastVisit"]}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),

                // Action Button
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showContextMenu(context);
                  },
                  icon: CustomIconWidget(
                    iconName: 'more_vert',
                    color: theme.textTheme.bodySmall?.color,
                    size: 5.w,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrowdIndicator(BuildContext context) {
    final crowdLevel = venue["crowdLevel"] as String;
    final theme = Theme.of(context);

    Color indicatorColor;
    String indicatorText;

    switch (crowdLevel.toLowerCase()) {
      case 'low':
        indicatorColor = AppTheme.successLight;
        indicatorText = 'Low';
        break;
      case 'medium':
        indicatorColor = AppTheme.warningLight;
        indicatorText = 'Medium';
        break;
      case 'high':
        indicatorColor = AppTheme.errorLight;
        indicatorText = 'High';
        break;
      default:
        indicatorColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
        indicatorText = 'Unknown';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: indicatorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: indicatorColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 2.w,
            height: 2.w,
            decoration: BoxDecoration(
              color: indicatorColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 1.w),
          Text(
            indicatorText,
            style: theme.textTheme.labelSmall?.copyWith(
              color: indicatorColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return AppTheme.successLight;
      case 'closed':
        return AppTheme.errorLight;
      case 'closing soon':
        return AppTheme.warningLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10.w,
                height: 0.5.h,
                margin: EdgeInsets.only(top: 2.h, bottom: 3.h),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'share',
                  color: Theme.of(context).colorScheme.primary,
                  size: 6.w,
                ),
                title: Text('Share Venue'),
                onTap: () {
                  Navigator.pop(context);
                  onShare?.call();
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'directions',
                  color: Theme.of(context).colorScheme.primary,
                  size: 6.w,
                ),
                title: Text('Get Directions'),
                onTap: () {
                  Navigator.pop(context);
                  onDirections?.call();
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'keyboard_arrow_up',
                  color: Theme.of(context).colorScheme.primary,
                  size: 6.w,
                ),
                title: Text('Move to Top'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement move to top functionality
                },
              ),
              const Divider(),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'delete',
                  color: AppTheme.errorLight,
                  size: 6.w,
                ),
                title: Text(
                  'Remove from Favorites',
                  style: TextStyle(color: AppTheme.errorLight),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onDelete?.call();
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
