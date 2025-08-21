import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VenueHeaderWidget extends StatelessWidget {
  final Map<String, dynamic> venue;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onShare;

  const VenueHeaderWidget({
    super.key,
    required this.venue,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> images = (venue["images"] as List).cast<String>();

    return SliverAppBar(
      expandedHeight: 40.h,
      pinned: true,
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      leading: Container(
        margin: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.scaffoldBackgroundColor
              .withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back_ios_new',
            color: AppTheme.lightTheme.primaryColor,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.scaffoldBackgroundColor
                .withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: CustomIconWidget(
              iconName: 'share',
              color: AppTheme.lightTheme.primaryColor,
              size: 20,
            ),
            onPressed: onShare,
          ),
        ),
        Container(
          margin: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.scaffoldBackgroundColor
                .withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: CustomIconWidget(
              iconName: isFavorite ? 'favorite' : 'favorite_border',
              color: isFavorite
                  ? AppTheme.lightTheme.colorScheme.secondary
                  : AppTheme.lightTheme.primaryColor,
              size: 20,
            ),
            onPressed: onFavoriteToggle,
          ),
        ),
        SizedBox(width: 2.w),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: PageView.builder(
          itemCount: images.length,
          itemBuilder: (context, index) {
            return CustomImageWidget(
              imageUrl: images[index],
              width: double.infinity,
              height: 40.h,
              fit: BoxFit.cover,
            );
          },
        ),
      ),
    );
  }
}
