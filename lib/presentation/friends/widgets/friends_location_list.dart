import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sizer/sizer.dart';

class FriendsLocationList extends StatelessWidget {
  final List<Map<String, dynamic>> friendsLocations;
  final Function(Map<String, dynamic>) onLocationTap;

  const FriendsLocationList({
    super.key,
    required this.friendsLocations,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    if (friendsLocations.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh will be handled by parent
      },
      color: Colors.purple,
      backgroundColor: Colors.grey[900],
      child: ListView.builder(
        padding: EdgeInsets.all(4.w),
        itemCount: friendsLocations.length,
        itemBuilder: (context, index) {
          final location = friendsLocations[index];
          return _buildLocationCard(location);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off,
            size: 80.sp,
            color: Colors.grey,
          ),
          SizedBox(height: 2.h),
          Text(
            'No friends sharing location',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'When friends share their location, they will appear here',
            style: GoogleFonts.inter(
              color: Colors.grey,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(Map<String, dynamic> location) {
    final user = location['user'];
    final updatedAt = _getTimeAgo(location['updated_at']);
    final distance = _calculateDistance(location);

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withAlpha(77), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onLocationTap(location),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with user info
                Row(
                  children: [
                    _buildAvatar(user),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['display_name'] ?? 'Unknown User',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                color: Colors.grey[400],
                                size: 3.5.w,
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                'Updated $updatedAt',
                                style: GoogleFonts.inter(
                                  color: Colors.grey[400],
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Status indicator
                    Container(
                      width: 2.w,
                      height: 2.w,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),

                // Location details
                Row(
                  children: [
                    Expanded(
                      child: _buildLocationDetail(
                        Icons.place,
                        'Address',
                        location['address'] ?? 'Location shared',
                      ),
                    ),
                    if (distance != null) ...[
                      SizedBox(width: 4.w),
                      _buildDistanceChip(distance),
                    ],
                  ],
                ),

                SizedBox(height: 1.5.h),

                // Coordinates (for debug or precise location)
                Row(
                  children: [
                    Expanded(
                      child: _buildLocationDetail(
                        Icons.my_location,
                        'Coordinates',
                        '${location['latitude'].toStringAsFixed(4)}, ${location['longitude'].toStringAsFixed(4)}',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => onLocationTap(location),
                        icon: Icon(Icons.map, size: 4.w),
                        label: Text(
                          'View on Map',
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 1.h),
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    IconButton(
                      onPressed: () => _showLocationOptions(location),
                      icon: Icon(
                        Icons.more_vert,
                        color: Colors.grey[400],
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Map<String, dynamic> user) {
    return CircleAvatar(
      radius: 6.w,
      backgroundColor: Colors.purple,
      child: user['avatar_url'] != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(6.w),
              child: CachedNetworkImage(
                imageUrl: user['avatar_url'],
                width: 12.w,
                height: 12.w,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 12.w,
                  height: 12.w,
                  color: Colors.purple[100],
                  child: Icon(
                    Icons.person,
                    color: Colors.purple,
                    size: 6.w,
                  ),
                ),
                errorWidget: (context, url, error) => Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 6.w,
                ),
              ),
            )
          : Icon(
              Icons.person,
              color: Colors.white,
              size: 6.w,
            ),
    );
  }

  Widget _buildLocationDetail(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: Colors.grey[500],
              size: 3.5.w,
            ),
            SizedBox(width: 1.5.w),
            Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.grey[500],
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: GoogleFonts.inter(
            color: Colors.grey[300],
            fontSize: 12.sp,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildDistanceChip(String distance) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: Colors.blue.withAlpha(51),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withAlpha(128)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.near_me,
            color: Colors.blue,
            size: 3.w,
          ),
          SizedBox(width: 1.w),
          Text(
            distance,
            style: GoogleFonts.inter(
              color: Colors.blue,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationOptions(Map<String, dynamic> location) {
    // Implement options like directions, share, etc.
    // This would typically show a bottom sheet or modal
  }

  String _getTimeAgo(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return '${difference.inDays}d ago';
      }
    } catch (e) {
      return 'recently';
    }
  }

  String? _calculateDistance(Map<String, dynamic> location) {
    // This would require current user location to calculate distance
    // For now, return a placeholder
    return '1.2 km';
  }
}
