import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class FriendsStatsWidget extends StatelessWidget {
  final Map<String, dynamic> stats;

  const FriendsStatsWidget({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Friends Statistics',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 3.h),

        // Stats Cards
        _buildStatsGrid(),

        SizedBox(height: 4.h),

        // Activity Summary
        _buildActivitySummary(),

        SizedBox(height: 4.h),

        // Tips Section
        _buildTipsSection(),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final totalFriends = stats['total_friends'] ?? 0;
    final pendingRequests = stats['pending_requests'] ?? 0;
    final activeFriends = stats['active_friends'] ?? 0;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 2.h,
      crossAxisSpacing: 4.w,
      childAspectRatio: 1.3,
      children: [
        _buildStatCard(
          icon: Icons.people,
          title: 'Total Friends',
          value: totalFriends.toString(),
          color: Colors.purple,
        ),
        _buildStatCard(
          icon: Icons.schedule,
          title: 'Pending Requests',
          value: pendingRequests.toString(),
          color: Colors.orange,
        ),
        _buildStatCard(
          icon: Icons.location_on,
          title: 'Active Now',
          value: activeFriends.toString(),
          color: Colors.green,
        ),
        _buildStatCard(
          icon: Icons.trending_up,
          title: 'This Month',
          value: '+${(totalFriends * 0.3).ceil()}',
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 8.w,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            title,
            style: GoogleFonts.inter(
              color: Colors.grey[400],
              fontSize: 11.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummary() {
    final totalFriends = stats['total_friends'] ?? 0;
    final pendingRequests = stats['pending_requests'] ?? 0;
    final activeFriends = stats['active_friends'] ?? 0;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: Colors.purple,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Activity Summary',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          if (totalFriends > 0) ...[
            _buildSummaryItem(
              'Connection Rate',
              '${((activeFriends / totalFriends) * 100).toStringAsFixed(1)}%',
              'of friends are active',
              Colors.green,
            ),
            SizedBox(height: 1.5.h),
          ],
          if (pendingRequests > 0) ...[
            _buildSummaryItem(
              'Pending Actions',
              pendingRequests.toString(),
              'friend requests waiting',
              Colors.orange,
            ),
            SizedBox(height: 1.5.h),
          ],
          _buildSummaryItem(
            'Social Score',
            _calculateSocialScore(totalFriends, activeFriends).toString(),
            'based on connections',
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
      String title, String value, String description, Color color) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 8.w,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Row(
                children: [
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      color: color,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      description,
                      style: GoogleFonts.inter(
                        color: Colors.grey[400],
                        fontSize: 11.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTipsSection() {
    final totalFriends = stats['total_friends'] ?? 0;
    final pendingRequests = stats['pending_requests'] ?? 0;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.blue.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb,
                color: Colors.blue,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Tips & Recommendations',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          if (totalFriends == 0) ...[
            _buildTipItem(
                '🎯', 'Start adding friends to see who is around you'),
          ] else if (totalFriends < 5) ...[
            _buildTipItem(
                '📱', 'Add more friends to enhance your nightlife experience'),
          ],
          if (pendingRequests > 0) ...[
            _buildTipItem('⏰', 'You have pending friend requests to review'),
          ],
          _buildTipItem(
              '🔒', 'Check your location sharing settings for privacy'),
          SizedBox(height: 1.h),
          _buildTipItem('🌟', 'Stay active to appear on your friends\' maps'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String emoji, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: 14.sp),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                color: Colors.grey[300],
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _calculateSocialScore(int totalFriends, int activeFriends) {
    if (totalFriends == 0) return 0;

    final baseScore = totalFriends * 10;
    final activityBonus = activeFriends * 5;
    final total = baseScore + activityBonus;

    return total.clamp(0, 100);
  }
}
