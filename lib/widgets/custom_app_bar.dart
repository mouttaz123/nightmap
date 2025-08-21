import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom app bar widget implementing Contemporary Spatial Minimalism
/// Provides clean navigation with contextual actions for social discovery
enum CustomAppBarVariant {
  /// Standard app bar with back button and title
  standard,

  /// Map view with search and profile actions
  mapView,

  /// Venue details with favorite and share actions
  venueDetails,

  /// Events discovery with filter action
  eventsDiscovery,

  /// Favorites list with search action
  favoritesList,

  /// Location permission with minimal styling
  locationPermission,
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.variant,
    this.title,
    this.showBackButton = true,
    this.onBackPressed,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.centerTitle = false,
  });

  /// The variant of the app bar to display
  final CustomAppBarVariant variant;

  /// The title to display in the app bar
  final String? title;

  /// Whether to show the back button
  final bool showBackButton;

  /// Callback when back button is pressed
  final VoidCallback? onBackPressed;

  /// Custom actions to display
  final List<Widget>? actions;

  /// Background color override
  final Color? backgroundColor;

  /// Foreground color override
  final Color? foregroundColor;

  /// Elevation of the app bar
  final double elevation;

  /// Whether to center the title
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      backgroundColor: backgroundColor ?? theme.appBarTheme.backgroundColor,
      foregroundColor: foregroundColor ?? theme.appBarTheme.foregroundColor,
      elevation: elevation,
      centerTitle: centerTitle,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
        statusBarBrightness: theme.brightness,
      ),
      leading: showBackButton ? _buildLeading(context) : null,
      title: _buildTitle(context),
      actions: actions ?? _buildActions(context),
    );
  }

  Widget? _buildLeading(BuildContext context) {
    switch (variant) {
      case CustomAppBarVariant.locationPermission:
        return null; // No back button for permission screen
      default:
        return IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            HapticFeedback.lightImpact();
            if (onBackPressed != null) {
              onBackPressed!();
            } else {
              Navigator.of(context).pop();
            }
          },
          tooltip: 'Back',
        );
    }
  }

  Widget? _buildTitle(BuildContext context) {
    final String displayTitle = title ?? _getDefaultTitle();

    if (displayTitle.isEmpty) return null;

    return Text(
      displayTitle,
      style: Theme.of(context).appBarTheme.titleTextStyle,
    );
  }

  String _getDefaultTitle() {
    switch (variant) {
      case CustomAppBarVariant.standard:
        return '';
      case CustomAppBarVariant.mapView:
        return 'Discover';
      case CustomAppBarVariant.venueDetails:
        return 'Venue Details';
      case CustomAppBarVariant.eventsDiscovery:
        return 'Events';
      case CustomAppBarVariant.favoritesList:
        return 'Favorites';
      case CustomAppBarVariant.locationPermission:
        return 'Location Access';
    }
  }

  List<Widget>? _buildActions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    switch (variant) {
      case CustomAppBarVariant.mapView:
        return [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Implement search functionality
            },
            tooltip: 'Search venues',
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Navigate to profile
            },
            tooltip: 'Profile',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.venueDetails:
        return [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(context, '/favorites-list');
            },
            tooltip: 'Add to favorites',
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Implement share functionality
            },
            tooltip: 'Share venue',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.eventsDiscovery:
        return [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Show filter bottom sheet
            },
            tooltip: 'Filter events',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.favoritesList:
        return [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Implement search in favorites
            },
            tooltip: 'Search favorites',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.standard:
      case CustomAppBarVariant.locationPermission:
        return null;
    }
  }
}
