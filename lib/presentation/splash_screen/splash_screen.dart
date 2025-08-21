import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/animated_logo_widget.dart';
import './widgets/gradient_background_widget.dart';
import './widgets/loading_indicator_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  double _loadingProgress = 0.0;
  String _loadingText = 'Initializing NightMap';
  bool _isLocationPermissionGranted = false;
  bool _isUserAuthenticated = false;
  bool _hasNetworkConnection = true;
  Timer? _progressTimer;
  Timer? _navigationTimer;

  final List<Map<String, dynamic>> _loadingSteps = [
    {'text': 'Initializing NightMap', 'duration': 800},
    {'text': 'Requesting location access', 'duration': 1000},
    {'text': 'Loading venue data', 'duration': 900},
    {'text': 'Checking user session', 'duration': 700},
    {'text': 'Connecting to real-time updates', 'duration': 600},
  ];

  @override
  void initState() {
    super.initState();
    _setSystemUIOverlay();
    _startInitialization();
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  void _setSystemUIOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppTheme.lightTheme.colorScheme.primary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  void _startInitialization() {
    int currentStep = 0;
    double progressPerStep = 1.0 / _loadingSteps.length;

    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (currentStep < _loadingSteps.length) {
        setState(() {
          _loadingProgress = (currentStep + 1) * progressPerStep;
          _loadingText = _loadingSteps[currentStep]['text'];
        });

        // Simulate step completion
        Timer(Duration(milliseconds: _loadingSteps[currentStep]['duration']),
            () {
          _performStepAction(currentStep);
        });

        currentStep++;
      } else {
        timer.cancel();
        _completeInitialization();
      }
    });
  }

  void _performStepAction(int step) {
    switch (step) {
      case 0:
        // Initialize app
        _initializeApp();
        break;
      case 1:
        // Request location permissions
        _requestLocationPermission();
        break;
      case 2:
        // Load venue data
        _loadVenueData();
        break;
      case 3:
        // Check user session
        _checkUserSession();
        break;
      case 4:
        // Establish WebSocket connections
        _establishConnections();
        break;
    }
  }

  void _initializeApp() {
    // Initialize core app services
    // This would typically initialize analytics, crash reporting, etc.
  }

  void _requestLocationPermission() {
    // Simulate location permission check
    // In real implementation, this would use geolocator package
    setState(() {
      _isLocationPermissionGranted = true; // Mock granted for demo
    });
  }

  void _loadVenueData() {
    // Simulate loading cached venue data
    // In real implementation, this would load from local storage
  }

  void _checkUserSession() {
    // Simulate user authentication check
    // In real implementation, this would check stored tokens
    setState(() {
      _isUserAuthenticated = false; // Mock new user for demo
    });
  }

  void _establishConnections() {
    // Simulate WebSocket connection establishment
    // In real implementation, this would connect to real-time venue updates
    setState(() {
      _hasNetworkConnection = true;
    });
  }

  void _completeInitialization() {
    _navigationTimer = Timer(const Duration(milliseconds: 500), () {
      _navigateToNextScreen();
    });
  }

  void _navigateToNextScreen() {
    if (!_hasNetworkConnection) {
      _showNetworkErrorDialog();
      return;
    }

    if (!_isLocationPermissionGranted) {
      Navigator.pushReplacementNamed(context, '/location-permission-request');
    } else if (_isUserAuthenticated) {
      Navigator.pushReplacementNamed(context, '/map-view');
    } else {
      // For demo purposes, go directly to map view
      // In real app, this would show onboarding
      Navigator.pushReplacementNamed(context, '/map-view');
    }
  }

  void _showNetworkErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lightTheme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'wifi_off',
                color: AppTheme.lightTheme.colorScheme.error,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'Connection Error',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            'Unable to connect to NightMap servers. Please check your internet connection and try again.',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _retryInitialization();
              },
              child: Text(
                'Retry',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _retryInitialization() {
    setState(() {
      _loadingProgress = 0.0;
      _loadingText = 'Initializing NightMap';
      _hasNetworkConnection = true;
    });
    _startInitialization();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient background
          const GradientBackgroundWidget(),

          // Safe area content
          SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Spacer to push content to center
                  const Spacer(flex: 2),

                  // Animated logo
                  const AnimatedLogoWidget(),

                  SizedBox(height: 4.h),

                  // App name
                  Text(
                    'NightMap',
                    style:
                        AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),

                  SizedBox(height: 1.h),

                  // Tagline
                  Text(
                    'Discover the Night',
                    style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                      letterSpacing: 0.5,
                    ),
                  ),

                  // Spacer
                  const Spacer(flex: 1),

                  // Loading indicator
                  LoadingIndicatorWidget(
                    loadingText: _loadingText,
                    progress: _loadingProgress,
                  ),

                  SizedBox(height: 8.h),

                  // Version info
                  Text(
                    'Version 1.0.0',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 2.5.w,
                    ),
                  ),

                  SizedBox(height: 2.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
