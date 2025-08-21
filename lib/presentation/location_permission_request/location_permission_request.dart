import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/location_icon_widget.dart';
import './widgets/permission_buttons_widget.dart';
import './widgets/permission_content_widget.dart';

class LocationPermissionRequest extends StatefulWidget {
  const LocationPermissionRequest({super.key});

  @override
  State<LocationPermissionRequest> createState() =>
      _LocationPermissionRequestState();
}

class _LocationPermissionRequestState extends State<LocationPermissionRequest> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Column(
                children: [
                  // Top spacing
                  SizedBox(height: 8.h),

                  // Location icon with animation
                  const LocationIconWidget(),

                  SizedBox(height: 6.h),

                  // Permission content
                  const Expanded(
                    child: PermissionContentWidget(),
                  ),

                  // Action buttons
                  PermissionButtonsWidget(
                    onEnableLocation: _handleEnableLocation,
                    onMaybeLater: _handleMaybeLater,
                  ),

                  SizedBox(height: 4.h),
                ],
              ),
            ),

            // Loading overlay
            if (_isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleEnableLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Request location permission
      final PermissionStatus status = await Permission.location.request();

      await Future.delayed(
          const Duration(milliseconds: 500)); // Brief delay for UX

      switch (status) {
        case PermissionStatus.granted:
          // Permission granted - navigate to map view
          HapticFeedback.mediumImpact();
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/map-view');
          }
          break;

        case PermissionStatus.denied:
          // Permission denied - show alternative options
          _showPermissionDeniedDialog();
          break;

        case PermissionStatus.permanentlyDenied:
          // Permission permanently denied - show settings redirect
          _showSettingsDialog();
          break;

        case PermissionStatus.restricted:
          // Permission restricted - show settings redirect
          _showSettingsDialog();
          break;

        default:
          // Handle other cases
          _showPermissionDeniedDialog();
          break;
      }
    } catch (e) {
      // Handle permission request error
      _showErrorDialog();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleMaybeLater() {
    // Navigate to map view with limited functionality
    Navigator.pushReplacementNamed(context, '/map-view');
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lightTheme.dialogBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Location Access Needed',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          content: Text(
            'To discover nearby venues and get personalized recommendations, please allow location access in your device settings.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleMaybeLater();
              },
              child: Text(
                'Continue Without',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleEnableLocation();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
              ),
              child: const Text('Try Again'),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lightTheme.dialogBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Open Settings',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          content: Text(
            'Location permission is disabled. Please enable it in Settings to discover nearby venues and get the full NightMap experience.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleMaybeLater();
              },
              child: Text(
                'Continue Without',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
              ),
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lightTheme.dialogBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Something Went Wrong',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          content: Text(
            'We encountered an issue while requesting location access. You can still explore venues manually.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleMaybeLater();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
              ),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }
}
