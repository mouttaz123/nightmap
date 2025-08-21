import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_export.dart';

class VenueDetailsCardWidget extends StatelessWidget {
  final Map<String, dynamic> venue;

  const VenueDetailsCardWidget({
    super.key,
    required this.venue,
  });

  Future<void> _launchPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> hours = venue["hours"] as Map<String, dynamic>;
    final String phone = venue["phone"] as String;
    final List<String> amenities = (venue["amenities"] as List).cast<String>();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Venue Details',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),

          // Operating Hours
          _buildDetailRow(
            icon: 'schedule',
            title: 'Hours',
            subtitle: '${hours["open"]} - ${hours["close"]}',
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: hours["isOpen"] == true ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                hours["isOpen"] == true ? 'Open' : 'Closed',
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Phone Number
          _buildDetailRow(
            icon: 'phone',
            title: 'Contact',
            subtitle: phone,
            onTap: () => _launchPhone(phone),
            trailing: CustomIconWidget(
              iconName: 'call',
              color: AppTheme.lightTheme.colorScheme.secondary,
              size: 20,
            ),
          ),

          SizedBox(height: 2.h),

          // Address
          _buildDetailRow(
            icon: 'location_on',
            title: 'Address',
            subtitle: venue["address"] as String,
            trailing: CustomIconWidget(
              iconName: 'directions',
              color: AppTheme.lightTheme.colorScheme.secondary,
              size: 20,
            ),
          ),

          SizedBox(height: 3.h),

          // Amenities
          Text(
            'Amenities',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children:
                amenities.map((amenity) => _buildAmenityChip(amenity)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: icon,
              color: AppTheme.lightTheme.colorScheme.secondary,
              size: 20,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityChip(String amenity) {
    IconData iconData;
    switch (amenity.toLowerCase()) {
      case 'wifi':
        iconData = Icons.wifi;
        break;
      case 'parking':
        iconData = Icons.local_parking;
        break;
      case 'outdoor seating':
        iconData = Icons.deck;
        break;
      case 'live music':
        iconData = Icons.music_note;
        break;
      case 'food':
        iconData = Icons.restaurant;
        break;
      default:
        iconData = Icons.check_circle;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            iconData,
            size: 16,
            color: AppTheme.lightTheme.colorScheme.secondary,
          ),
          SizedBox(width: 1.w),
          Text(
            amenity,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
