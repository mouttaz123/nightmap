import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class FavoritesEmptyState extends StatelessWidget {
  final String type; // 'venues' or 'events'
  final VoidCallback? onDiscoverPressed;

  const FavoritesEmptyState({
    super.key,
    required this.type,
    this.onDiscoverPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Empty State Illustration
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: type == 'venues' ? 'location_on' : 'event',
                  color: colorScheme.primary.withValues(alpha: 0.6),
                  size: 20.w,
                ),
              ),
            ),

            SizedBox(height: 4.h),

            // Empty State Title
            Text(
              type == 'venues'
                  ? 'No Favorite Venues Yet'
                  : 'No Favorite Events Yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 2.h),

            // Empty State Description
            Text(
              type == 'venues'
                  ? 'Start exploring to discover amazing venues and add them to your favorites for quick access.'
                  : 'Browse upcoming events and save the ones you\'re interested in to never miss out.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.textTheme.bodySmall?.color,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 6.h),

            // CTA Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onDiscoverPressed?.call();
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName:
                          type == 'venues' ? 'explore' : 'event_available',
                      color: theme.elevatedButtonTheme.style?.foregroundColor
                          ?.resolve({}),
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      type == 'venues' ? 'Discover Venues' : 'Browse Events',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.elevatedButtonTheme.style?.foregroundColor
                            ?.resolve({}),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 3.h),

            // Secondary Action
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pushNamed(context, '/map-view');
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'map',
                    color: colorScheme.primary,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Explore Map',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
