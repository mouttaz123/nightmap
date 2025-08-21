import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LocationIconWidget extends StatefulWidget {
  const LocationIconWidget({super.key});

  @override
  State<LocationIconWidget> createState() => _LocationIconWidgetState();
}

class _LocationIconWidgetState extends State<LocationIconWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30.w,
      height: 30.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated radar pulse rings
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Outer pulse ring
                  Container(
                    width: 30.w * _pulseAnimation.value,
                    height: 30.w * _pulseAnimation.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.secondary
                            .withValues(
                                alpha: 0.3 * (1 - _pulseAnimation.value)),
                        width: 2,
                      ),
                    ),
                  ),
                  // Middle pulse ring
                  Container(
                    width: 20.w * _pulseAnimation.value,
                    height: 20.w * _pulseAnimation.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.secondary
                            .withValues(
                                alpha: 0.5 * (1 - _pulseAnimation.value)),
                        width: 2,
                      ),
                    ),
                  ),
                  // Inner pulse ring
                  Container(
                    width: 10.w * _pulseAnimation.value,
                    height: 10.w * _pulseAnimation.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.secondary
                            .withValues(
                                alpha: 0.7 * (1 - _pulseAnimation.value)),
                        width: 2,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          // Central location icon
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.lightTheme.colorScheme.secondary,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.shadow,
                  offset: const Offset(0, 2),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'location_on',
                color: Colors.white,
                size: 6.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
