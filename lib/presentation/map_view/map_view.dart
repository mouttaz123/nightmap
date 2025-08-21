
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/filter_bottom_sheet.dart';
import './widgets/floating_search_bar.dart';
import './widgets/heat_map_widget.dart';
import './widgets/venue_list_bottom_sheet.dart';
import './widgets/venue_preview_card.dart';

/// Map View - Interactive Google Maps with heat zones for traffic visualization
/// Features real mapping with crowd analytics overlay and venue search
class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with TickerProviderStateMixin {
  int _currentBottomNavIndex = 0;
  Map<String, dynamic>? _selectedVenue;
  Set<String> _selectedFilters = {'bar', 'club', 'restaurant', 'lounge'};
  String _searchQuery = '';
  bool _showCurrentLocation = true;
  bool _showHeatMap = true;

  GoogleMapController? _mapController;
  late AnimationController _markerAnimationController;
  late AnimationController _previewCardController;

  // Current location
  LatLng _currentPosition = const LatLng(40.7589, -73.9851); // Default NYC
  bool _locationPermissionGranted = false;

  // Map configuration
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(40.7589, -73.9851), // Times Square, NYC
    zoom: 15.0,
  );

  // Mock venue data with real coordinates
  final List<Map<String, dynamic>> _venues = [
    {
      "id": 1,
      "name": "The Rooftop Lounge",
      "type": "lounge",
      "crowdLevel": "moderate",
      "latitude": 40.7589,
      "longitude": -73.9851,
      "distance": "0.3",
      "waitTime": 15,
      "image":
          "https://images.unsplash.com/photo-1514933651103-005eec06c04b?fm=jpg&q=60&w=3000",
      "isFavorite": false,
      "isOpen": true,
      "rating": 4.5,
      "priceLevel": "\$\$\$",
    },
    {
      "id": 2,
      "name": "Electric Nights Club",
      "type": "club",
      "crowdLevel": "at_capacity",
      "latitude": 40.7614,
      "longitude": -73.9776,
      "distance": "0.7",
      "waitTime": 25,
      "image":
          "https://images.unsplash.com/photo-1571266028243-d220c9c3b2d2?fm=jpg&q=60&w=3000",
      "isFavorite": true,
      "isOpen": true,
      "rating": 4.2,
      "priceLevel": "\$\$\$\$",
    },
    {
      "id": 3,
      "name": "Craft & Co. Brewery",
      "type": "brewery",
      "crowdLevel": "low",
      "latitude": 40.7505,
      "longitude": -73.9934,
      "distance": "1.2",
      "waitTime": 5,
      "image":
          "https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?fm=jpg&q=60&w=3000",
      "isFavorite": false,
      "isOpen": true,
      "rating": 4.7,
      "priceLevel": "\$\$",
    },
    {
      "id": 4,
      "name": "Midnight Kitchen",
      "type": "restaurant",
      "crowdLevel": "busy",
      "latitude": 40.7648,
      "longitude": -73.9808,
      "distance": "0.9",
      "waitTime": 20,
      "image":
          "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?fm=jpg&q=60&w=3000",
      "isFavorite": false,
      "isOpen": true,
      "rating": 4.3,
      "priceLevel": "\$\$\$",
    },
    {
      "id": 5,
      "name": "Skyline Sports Bar",
      "type": "bar",
      "crowdLevel": "at_capacity",
      "latitude": 40.7580,
      "longitude": -73.9855,
      "distance": "0.4",
      "waitTime": 45,
      "image":
          "https://images.unsplash.com/photo-1572116469696-31de0f17cc34?fm=jpg&q=60&w=3000",
      "isFavorite": true,
      "isOpen": true,
      "rating": 4.1,
      "priceLevel": "\$\$",
    },
    {
      "id": 6,
      "name": "Harmony Karaoke Lounge",
      "type": "karaoke",
      "crowdLevel": "moderate",
      "latitude": 40.7556,
      "longitude": -73.9863,
      "distance": "0.6",
      "waitTime": 10,
      "image":
          "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?fm=jpg&q=60&w=3000",
      "isFavorite": false,
      "isOpen": true,
      "rating": 4.4,
      "priceLevel": "\$\$",
    },
    {
      "id": 7,
      "name": "Underground Jazz Club",
      "type": "club",
      "crowdLevel": "busy",
      "latitude": 40.7590,
      "longitude": -73.9845,
      "distance": "0.2",
      "waitTime": 30,
      "image":
          "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?fm=jpg&q=60&w=3000",
      "isFavorite": false,
      "isOpen": true,
      "rating": 4.6,
      "priceLevel": "\$\$\$",
    },
  ];

  final List<String> _searchSuggestions = [
    'The Rooftop Lounge',
    'Electric Nights Club',
    'Craft & Co. Brewery',
    'Midnight Kitchen',
    'Skyline Sports Bar',
    'Harmony Karaoke Lounge',
    'bars near me',
    'nightclubs',
    'restaurants',
    'lounges',
    'breweries',
    'karaoke',
  ];

  @override
  void initState() {
    super.initState();
    _markerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _previewCardController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _requestLocationPermission();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    _markerAnimationController.dispose();
    _previewCardController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        setState(() {
          _locationPermissionGranted = true;
        });
        _getCurrentLocation();
      }
    } catch (e) {
      debugPrint('Location permission error: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      if (_locationPermissionGranted) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() {
          _currentPosition = LatLng(position.latitude, position.longitude);
        });
      }
    } catch (e) {
      debugPrint('Get location error: $e');
    }
  }

  void _startRealTimeUpdates() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        setState(() {
          // Simulate crowd level changes
          for (var venue in _venues) {
            final crowdLevels = ['low', 'moderate', 'busy', 'at_capacity'];
            venue['crowdLevel'] = crowdLevels[DateTime.now().millisecond % 4];
          }
        });
        _startRealTimeUpdates();
      }
    });
  }

  List<Map<String, dynamic>> get _filteredVenues {
    return _venues.where((venue) {
      final matchesFilter =
          _selectedFilters.isEmpty || _selectedFilters.contains(venue['type']);
      final matchesSearch = _searchQuery.isEmpty ||
          (venue['name'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (venue['type'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }

  Set<Marker> get _markers {
    return _filteredVenues.map((venue) {
      return Marker(
        markerId: MarkerId('venue_${venue['id']}'),
        position: LatLng(venue['latitude'], venue['longitude']),
        onTap: () => _onVenueMarkerTap(venue),
        icon: _getMarkerIcon(venue['crowdLevel']),
        infoWindow: InfoWindow(
          title: venue['name'],
          snippet: 'Traffic: ${venue['crowdLevel']} • ${venue['distance']}km',
        ),
      );
    }).toSet();
  }

  BitmapDescriptor _getMarkerIcon(String crowdLevel) {
    // Return different marker colors based on crowd level
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case 'moderate':
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueYellow);
      case 'busy':
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange);
      case 'at_capacity':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      default:
        return BitmapDescriptor.defaultMarker;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.mapView,
        title: 'Interactive Map',
        actions: [
          IconButton(
            icon: Icon(
              _showHeatMap ? Icons.layers : Icons.layers_outlined,
              color: _showHeatMap
                  ? AppTheme.lightTheme.colorScheme.secondary
                  : null,
            ),
            onPressed: _toggleHeatMap,
            tooltip: 'Toggle Heat Map',
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildGoogleMap(),
          _buildFloatingSearchBar(),
          _buildMapControls(),
          if (_selectedVenue != null) _buildVenuePreviewCard(),
          _buildVenueListBottomSheet(),
        ],
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomNavIndex,
        onTap: _onBottomNavTap,
        variant: CustomBottomBarVariant.standard,
      ),
    );
  }

  Widget _buildGoogleMap() {
    return GoogleMap(
      initialCameraPosition: _initialPosition,
      onMapCreated: _onMapCreated,
      onTap: _onMapTap,
      markers: _markers,
      circles: _showHeatMap
          ? HeatMapWidget.generateHeatMapCircles(_filteredVenues)
          : {},
      polygons: _showHeatMap
          ? HeatMapWidget.generateHeatMapPolygons(_filteredVenues)
          : {},
      myLocationEnabled: _locationPermissionGranted,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: true,
      trafficEnabled: true,
      buildingsEnabled: true,
      indoorViewEnabled: true,
      mapType: MapType.normal,
      style: _getMapStyle(),
    );
  }

  Widget _buildFloatingSearchBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: FloatingSearchBar(
          onSearch: _onSearch,
          onFilterTap: _showFilterBottomSheet,
          suggestions: _getFilteredSuggestions(),
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      right: 4.w,
      bottom: 35.h,
      child: Column(
        children: [
          // Current location button
          FloatingActionButton(
            mini: true,
            heroTag: "location_btn",
            onPressed: _centerOnCurrentLocation,
            backgroundColor: AppTheme.lightTheme.cardColor,
            foregroundColor: AppTheme.lightTheme.colorScheme.secondary,
            child: CustomIconWidget(
              iconName: 'my_location',
              color: AppTheme.lightTheme.colorScheme.secondary,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          // Zoom in button
          FloatingActionButton(
            mini: true,
            heroTag: "zoom_in_btn",
            onPressed: _zoomIn,
            backgroundColor: AppTheme.lightTheme.cardColor,
            foregroundColor: AppTheme.lightTheme.colorScheme.secondary,
            child: const Icon(Icons.add, size: 20),
          ),
          const SizedBox(height: 5),
          // Zoom out button
          FloatingActionButton(
            mini: true,
            heroTag: "zoom_out_btn",
            onPressed: _zoomOut,
            backgroundColor: AppTheme.lightTheme.cardColor,
            foregroundColor: AppTheme.lightTheme.colorScheme.secondary,
            child: const Icon(Icons.remove, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildVenuePreviewCard() {
    return Positioned(
      bottom: 32.h,
      left: 0,
      right: 0,
      child: AnimatedSlide(
        offset: _selectedVenue != null ? Offset.zero : const Offset(0, 1),
        duration: const Duration(milliseconds: 250),
        child: VenuePreviewCard(
          venue: _selectedVenue!,
          onTap: () => _navigateToVenueDetails(_selectedVenue!),
          onFavorite: () => _toggleFavorite(_selectedVenue!),
        ),
      ),
    );
  }

  Widget _buildVenueListBottomSheet() {
    return VenueListBottomSheet(
      venues: _filteredVenues,
      onVenueTap: _navigateToVenueDetails,
      onFavoriteTap: _toggleFavorite,
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_showHeatMap) {
      _updateHeatMap();
    }
  }

  void _onMapTap(LatLng position) {
    setState(() {
      _selectedVenue = null;
    });
  }

  void _updateHeatMap() {
    // Heat map is handled via circles and polygons in the GoogleMap widget
    setState(() {});
  }

  void _toggleHeatMap() {
    HapticFeedback.lightImpact();
    setState(() {
      _showHeatMap = !_showHeatMap;
    });
  }

  void _zoomIn() async {
    if (_mapController != null) {
      await _mapController!.animateCamera(CameraUpdate.zoomIn());
    }
  }

  void _zoomOut() async {
    if (_mapController != null) {
      await _mapController!.animateCamera(CameraUpdate.zoomOut());
    }
  }

  void _centerOnCurrentLocation() async {
    HapticFeedback.lightImpact();
    if (_mapController != null) {
      if (_locationPermissionGranted) {
        await _getCurrentLocation();
      }
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentPosition,
            zoom: 15.0,
          ),
        ),
      );
    }
  }

  List<String> _getFilteredSuggestions() {
    if (_searchQuery.isEmpty) return _searchSuggestions.take(5).toList();
    return _searchSuggestions
        .where((suggestion) =>
            suggestion.toLowerCase().contains(_searchQuery.toLowerCase()))
        .take(5)
        .toList();
  }

  void _onVenueMarkerTap(Map<String, dynamic> venue) {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedVenue = venue;
    });
    _previewCardController.forward();

    // Center map on selected venue
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(venue['latitude'], venue['longitude']),
          zoom: 16.0,
        ),
      ),
    );
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        selectedFilters: _selectedFilters,
        onFiltersChanged: (filters) {
          setState(() {
            _selectedFilters = filters;
            _selectedVenue = null;
          });
        },
      ),
    );
  }

  void _navigateToVenueDetails(Map<String, dynamic> venue) {
    Navigator.pushNamed(context, '/venue-details', arguments: venue);
  }

  void _toggleFavorite(Map<String, dynamic> venue) {
    HapticFeedback.lightImpact();
    setState(() {
      venue['isFavorite'] = !(venue['isFavorite'] as bool? ?? false);
    });
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });
  }

  String _getMapStyle() {
    // Custom map style for better heat map visibility
    return '''
    [
      {
        "featureType": "poi",
        "elementType": "labels",
        "stylers": [{"visibility": "off"}]
      },
      {
        "featureType": "transit",
        "elementType": "labels",
        "stylers": [{"visibility": "off"}]
      }
    ]
    ''';
  }
}
