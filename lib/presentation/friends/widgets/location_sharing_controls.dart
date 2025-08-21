import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class LocationSharingControls extends StatelessWidget {
  final String status;
  final Function(String) onStatusChanged;

  const LocationSharingControls({
    super.key,
    required this.status,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(4.w),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor().withAlpha(77),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getStatusIcon(),
                color: _getStatusColor(),
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Location Sharing',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getStatusColor().withAlpha(51),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(),
                  style: GoogleFonts.inter(
                    color: _getStatusColor(),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Status Description
          Text(
            _getStatusDescription(),
            style: GoogleFonts.inter(
              color: Colors.grey[400],
              fontSize: 12.sp,
            ),
          ),

          SizedBox(height: 2.h),

          // Control Buttons
          Row(
            children: [
              Expanded(
                child: _buildControlButton(
                  'Active',
                  'active',
                  Icons.location_on,
                  Colors.green,
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildControlButton(
                  'Paused',
                  'paused',
                  Icons.pause_circle,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildControlButton(
                  'Stopped',
                  'stopped',
                  Icons.stop_circle,
                  Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(
      String label, String value, IconData icon, Color color) {
    final isSelected = status == value;

    return GestureDetector(
      onTap: () => onStatusChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(51) : Colors.grey[800],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey[700]!,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? color : Colors.grey[400],
              size: 5.w,
            ),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected ? color : Colors.grey[400],
                fontSize: 11.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'paused':
        return Colors.orange;
      case 'stopped':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case 'active':
        return Icons.location_on;
      case 'paused':
        return Icons.pause_circle;
      case 'stopped':
        return Icons.stop_circle;
      default:
        return Icons.location_disabled;
    }
  }

  String _getStatusText() {
    switch (status) {
      case 'active':
        return 'LIVE';
      case 'paused':
        return 'PAUSED';
      case 'stopped':
        return 'OFFLINE';
      default:
        return 'UNKNOWN';
    }
  }

  String _getStatusDescription() {
    switch (status) {
      case 'active':
        return 'Your location is being shared with friends in real-time';
      case 'paused':
        return 'Location sharing is temporarily paused';
      case 'stopped':
        return 'Your location is not being shared with anyone';
      default:
        return 'Location sharing status unknown';
    }
  }
}
