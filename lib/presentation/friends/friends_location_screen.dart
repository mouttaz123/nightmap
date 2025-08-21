import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../services/auth_service.dart';
import '../../services/friends_service.dart';
import './widgets/friends_location_list.dart';
import './widgets/location_sharing_controls.dart';

class FriendsLocationScreen extends StatefulWidget {
  const FriendsLocationScreen({super.key});

  @override
  State<FriendsLocationScreen> createState() => _FriendsLocationScreenState();
}

class _FriendsLocationScreenState extends State<FriendsLocationScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final FriendsService _friendsService = FriendsService.instance;
  final AuthService _authService = AuthService.instance;

  GoogleMapController? _mapController;
  List<Map<String, dynamic>> _friendsLocations = [];
  Position? _currentPosition;
  bool _isLoading = false;
  bool _locationPermissionGranted = false;
  String _errorMessage = '';
  String _locationSharingStatus = 'active';

  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeLocation();
    _loadFriendsLocations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    if (!_authService.isSignedIn) return;

    setState(() => _isLoading = true);

    try {
      // Check and request location permission
      final permission = await Permission.location.request();
      if (permission.isGranted) {
        _locationPermissionGranted = true;
        await _getCurrentLocation();
      } else {
        setState(() => _errorMessage =
            'Location permission required for friends location sharing');
      }
    } catch (error) {
      setState(() => _errorMessage = 'Failed to initialize location: $error');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() => _currentPosition = position);

      // Update location in database
      await _friendsService.updateLocation(
        position.latitude,
        position.longitude,
        address: 'Current Location', // Could be enhanced with reverse geocoding
      );

      _updateMapCamera();
    } catch (error) {
      setState(() => _errorMessage = 'Failed to get current location: $error');
    }
  }

  Future<void> _loadFriendsLocations() async {
    if (!_authService.isSignedIn) return;

    try {
      final locations = await _friendsService.getFriendsLocations();
      setState(() {
        _friendsLocations = locations;
        _updateMapMarkers();
      });
    } catch (error) {
      setState(
          () => _errorMessage = 'Failed to load friends locations: $error');
    }
  }

  void _updateMapCamera() {
    if (_mapController != null && _currentPosition != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target:
                LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            zoom: 14,
          ),
        ),
      );
    }
  }

  void _updateMapMarkers() {
    final markers = <Marker>{};

    // Add current user location
    if (_currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_user'),
          position:
              LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }

    // Add friends locations
    for (int i = 0; i < _friendsLocations.length; i++) {
      final location = _friendsLocations[i];
      final user = location['user'];

      markers.add(
        Marker(
          markerId: MarkerId(user['id']),
          position: LatLng(
            location['latitude'].toDouble(),
            location['longitude'].toDouble(),
          ),
          infoWindow: InfoWindow(
            title: user['display_name'] ?? 'Friend',
            snippet: location['address'] ?? 'Location shared',
          ),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
        ),
      );
    }

    setState(() => _markers.clear());
    setState(() => _markers.addAll(markers));
  }

  Future<void> _toggleLocationSharing(String status) async {
    try {
      await _friendsService.toggleLocationSharing(status);
      setState(() => _locationSharingStatus = status);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Location sharing ${status == 'active' ? 'enabled' : 'disabled'}'),
          backgroundColor: status == 'active' ? Colors.green : Colors.orange,
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_authService.isSignedIn) {
      return _buildSignInPrompt();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          'Friends Location',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            onPressed: _locationPermissionGranted
                ? _getCurrentLocation
                : _initializeLocation,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadFriendsLocations,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.purple,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.map), text: 'Map'),
            Tab(icon: Icon(Icons.list), text: 'List'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Location Sharing Controls
          LocationSharingControls(
            status: _locationSharingStatus,
            onStatusChanged: _toggleLocationSharing,
          ),

          // Main Content
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.purple))
                : _errorMessage.isNotEmpty
                    ? _buildErrorWidget()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildMapView(),
                          _buildListView(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInPrompt() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_on,
              size: 80.sp,
              color: Colors.purple,
            ),
            SizedBox(height: 2.h),
            Text(
              'Sign in to see friends locations',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Connect with friends and share live locations',
              style: GoogleFonts.inter(
                color: Colors.grey,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/auth'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.5.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                'Sign In',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 60.sp,
            color: Colors.red,
          ),
          SizedBox(height: 2.h),
          Text(
            'Location Error',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              _errorMessage,
              style: GoogleFonts.inter(
                color: Colors.grey,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 2.h),
          ElevatedButton(
            onPressed: () => _initializeLocation(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              'Try Again',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView() {
    if (!_locationPermissionGranted) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_disabled,
              size: 60.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 2.h),
            Text(
              'Location Permission Required',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Enable location access to see the map',
              style: GoogleFonts.inter(
                color: Colors.grey,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 2.h),
            ElevatedButton(
              onPressed: _initializeLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                'Enable Location',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GoogleMap(
      onMapCreated: (GoogleMapController controller) {
        _mapController = controller;
        _updateMapCamera();
      },
      initialCameraPosition: CameraPosition(
        target: _currentPosition != null
            ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
            : const LatLng(40.7589, -73.9851), // Default to NYC
        zoom: 14,
      ),
      markers: _markers,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      mapType: MapType.normal,
      style: '''
        [
          {
            "elementType": "geometry",
            "stylers": [{"color": "#212121"}]
          },
          {
            "elementType": "labels.icon",
            "stylers": [{"visibility": "off"}]
          },
          {
            "elementType": "labels.text.fill",
            "stylers": [{"color": "#757575"}]
          },
          {
            "elementType": "labels.text.stroke",
            "stylers": [{"color": "#212121"}]
          }
        ]
      ''',
    );
  }

  Widget _buildListView() {
    return FriendsLocationList(
      friendsLocations: _friendsLocations,
      onLocationTap: (location) {
        _tabController.animateTo(0);
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(
                location['latitude'].toDouble(),
                location['longitude'].toDouble(),
              ),
              zoom: 16,
            ),
          ),
        );
      },
    );
  }
}
