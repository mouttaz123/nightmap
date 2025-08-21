import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom bottom navigation bar implementing Contemporary Spatial Minimalism
/// Provides essential navigation for social discovery with clear visual hierarchy
enum CustomBottomBarVariant {
  /// Standard bottom navigation with all tabs
  standard,

  /// Map-focused navigation with reduced options
  mapFocused,

  /// Events-focused navigation
  eventsFocused,
}

class CustomBottomBar extends StatelessWidget {
  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.variant = CustomBottomBarVariant.standard,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
  });

  /// Current selected index
  final int currentIndex;

  /// Callback when tab is tapped
  final ValueChanged<int> onTap;

  /// Variant of the bottom bar
  final CustomBottomBarVariant variant;

  /// Background color override
  final Color? backgroundColor;

  /// Selected item color override
  final Color? selectedItemColor;

  /// Unselected item color override
  final Color? unselectedItemColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color:
            backgroundColor ?? theme.bottomNavigationBarTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            offset: const Offset(0, -2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            HapticFeedback.lightImpact();
            _handleNavigation(context, index);
            onTap(index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: selectedItemColor ??
              theme.bottomNavigationBarTheme.selectedItemColor,
          unselectedItemColor: unselectedItemColor ??
              theme.bottomNavigationBarTheme.unselectedItemColor,
          selectedLabelStyle: theme.bottomNavigationBarTheme.selectedLabelStyle,
          unselectedLabelStyle:
              theme.bottomNavigationBarTheme.unselectedLabelStyle,
          items: _buildNavigationItems(context),
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _buildNavigationItems(BuildContext context) {
    switch (variant) {
      case CustomBottomBarVariant.standard:
        return [
          const BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map_rounded),
            label: 'Map',
            tooltip: 'Discover venues on map',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event_rounded),
            label: 'Events',
            tooltip: 'Browse events',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
            tooltip: 'Your favorite venues',
          ),
        ];

      case CustomBottomBarVariant.mapFocused:
        return [
          const BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map_rounded),
            label: 'Map',
            tooltip: 'Discover venues on map',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
            tooltip: 'Your favorite venues',
          ),
        ];

      case CustomBottomBarVariant.eventsFocused:
        return [
          const BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event_rounded),
            label: 'Events',
            tooltip: 'Browse events',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map_rounded),
            label: 'Map',
            tooltip: 'Discover venues on map',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
            tooltip: 'Your favorite venues',
          ),
        ];
    }
  }

  void _handleNavigation(BuildContext context, int index) {
    switch (variant) {
      case CustomBottomBarVariant.standard:
        switch (index) {
          case 0:
            Navigator.pushNamed(context, '/map-view');
            break;
          case 1:
            Navigator.pushNamed(context, '/events-discovery');
            break;
          case 2:
            Navigator.pushNamed(context, '/favorites-list');
            break;
        }
        break;

      case CustomBottomBarVariant.mapFocused:
        switch (index) {
          case 0:
            Navigator.pushNamed(context, '/map-view');
            break;
          case 1:
            Navigator.pushNamed(context, '/favorites-list');
            break;
        }
        break;

      case CustomBottomBarVariant.eventsFocused:
        switch (index) {
          case 0:
            Navigator.pushNamed(context, '/events-discovery');
            break;
          case 1:
            Navigator.pushNamed(context, '/map-view');
            break;
          case 2:
            Navigator.pushNamed(context, '/favorites-list');
            break;
        }
        break;
    }
  }
}
