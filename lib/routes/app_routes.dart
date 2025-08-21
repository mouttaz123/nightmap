import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/venue_details/venue_details.dart';
import '../presentation/favorites_list/favorites_list.dart';
import '../presentation/events_discovery/events_discovery.dart';
import '../presentation/location_permission_request/location_permission_request.dart';
import '../presentation/map_view/map_view.dart';
import '../presentation/friends/friends_screen.dart';
import '../presentation/friends/friends_location_screen.dart';
import '../presentation/auth/auth_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String venueDetails = '/venue-details';
  static const String favoritesList = '/favorites-list';
  static const String eventsDiscovery = '/events-discovery';
  static const String locationPermissionRequest =
      '/location-permission-request';
  static const String mapView = '/map-view';
  static const String friends = '/friends';
  static const String friendsLocation = '/friends-location';
  static const String auth = '/auth';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    venueDetails: (context) => const VenueDetails(),
    favoritesList: (context) => const FavoritesList(),
    eventsDiscovery: (context) => const EventsDiscovery(),
    locationPermissionRequest: (context) => const LocationPermissionRequest(),
    mapView: (context) => const MapView(),
    friends: (context) => const FriendsScreen(),
    friendsLocation: (context) => const FriendsLocationScreen(),
    auth: (context) => const AuthScreen(),
    // TODO: Add your other routes here
  };
}
