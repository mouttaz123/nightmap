import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sizer/sizer.dart';

class FriendCard extends StatelessWidget {
  final Map<String, dynamic> friend;
  final VoidCallback onRemove;

  const FriendCard({
    super.key,
    required this.friend,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!, width: 1),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(3.w),
        leading: _buildAvatar(),
        title: Text(
          friend['display_name'] ?? 'Unknown User',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: friend['bio'] != null
            ? Text(
                friend['bio'],
                style: GoogleFonts.inter(
                  color: Colors.grey[400],
                  fontSize: 12.sp,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: Colors.grey[400],
          ),
          color: Colors.grey[800],
          onSelected: (value) {
            switch (value) {
              case 'view':
                _viewProfile(context);
                break;
              case 'remove':
                _showRemoveConfirmation(context);
                break;
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<String>(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.person, color: Colors.grey[300]),
                  SizedBox(width: 2.w),
                  Text(
                    'View Profile',
                    style: GoogleFonts.inter(color: Colors.grey[300]),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'remove',
              child: Row(
                children: [
                  Icon(Icons.person_remove, color: Colors.red[300]),
                  SizedBox(width: 2.w),
                  Text(
                    'Remove Friend',
                    style: GoogleFonts.inter(color: Colors.red[300]),
                  ),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _viewProfile(context),
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 6.w,
      backgroundColor: Colors.purple,
      child: friend['avatar_url'] != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(6.w),
              child: CachedNetworkImage(
                imageUrl: friend['avatar_url'],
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

  void _viewProfile(BuildContext context) {
    Navigator.pushNamed(
      context,
      '/profile',
      arguments: {'userId': friend['id']},
    );
  }

  void _showRemoveConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text(
            'Remove Friend',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to remove ${friend['display_name']} from your friends list?',
            style: GoogleFonts.inter(
              color: Colors.grey[300],
              fontSize: 14.sp,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  color: Colors.grey[400],
                  fontSize: 14.sp,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRemove();
              },
              child: Text(
                'Remove',
                style: GoogleFonts.inter(
                  color: Colors.red,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
