import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/action_buttons_widget.dart';
import './widgets/crowd_indicator_widget.dart';
import './widgets/events_list_widget.dart';
import './widgets/live_updates_widget.dart';
import './widgets/venue_details_card_widget.dart';
import './widgets/venue_header_widget.dart';
import './widgets/venue_info_widget.dart';

class VenueDetails extends StatefulWidget {
  const VenueDetails({super.key});

  @override
  State<VenueDetails> createState() => _VenueDetailsState();
}

class _VenueDetailsState extends State<VenueDetails> {
  bool _isFavorite = false;
  late ScrollController _scrollController;

  // Mock venue data
  final Map<String, dynamic> _venueData = {
    "id": 1,
    "name": "The Rooftop Lounge",
    "address": "123 Downtown Ave, Metro City, MC 12345",
    "rating": 4.5,
    "reviewCount": 342,
    "verified": true,
    "crowdLevel": 75,
    "waitTime": "15-20 min",
    "phone": "+1 (555) 123-4567",
    "hours": {
      "open": "5:00 PM",
      "close": "2:00 AM",
      "isOpen": true,
    },
    "amenities": ["WiFi", "Parking", "Outdoor Seating", "Live Music", "Food"],
    "images": [
      "https://images.unsplash.com/photo-1514933651103-005eec06c04b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "https://images.unsplash.com/photo-1566417713940-fe7c737a9ef2?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "https://images.unsplash.com/photo-1543007630-9710e4a00a20?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    ],
  };

  final List<Map<String, dynamic>> _liveUpdates = [
    {
      "id": 1,
      "type": "checkin",
      "userName": "Sarah M.",
      "action": "just checked in",
      "timestamp": "2 minutes ago",
    },
    {
      "id": 2,
      "type": "review",
      "userName": "Mike R.",
      "action": "left a 5-star review",
      "timestamp": "5 minutes ago",
    },
    {
      "id": 3,
      "type": "checkin",
      "userName": "Jessica L.",
      "action": "checked in with 3 friends",
      "timestamp": "8 minutes ago",
    },
    {
      "id": 4,
      "type": "review",
      "userName": "David K.",
      "action": "shared a photo",
      "timestamp": "12 minutes ago",
    },
  ];

  final List<Map<String, dynamic>> _tonightEvents = [
    {
      "id": 1,
      "name": "Live Jazz Night",
      "time": "9:00 PM - 12:00 AM",
      "price": "Free",
      "attendees": 45,
      "description":
          "Enjoy smooth jazz with local artists in our intimate setting.",
    },
    {
      "id": 2,
      "name": "DJ Sarah's Electronic Mix",
      "time": "10:30 PM - 2:00 AM",
      "price": "\$15",
      "attendees": 78,
      "description":
          "Dance the night away with the city's hottest electronic beats.",
    },
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFavorite() {
    HapticFeedback.lightImpact();
    setState(() {
      _isFavorite = !_isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(_isFavorite ? 'Added to favorites' : 'Removed from favorites'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareVenue() {
    HapticFeedback.lightImpact();
    final String venueName = _venueData["name"] as String;
    final String address = _venueData["address"] as String;
    final String shareText =
        'Check out $venueName at $address! Found it on NightMap 🌃';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing: $shareText'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _checkIn() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Check In'),
          content: Text(
              'Thanks for checking in at ${_venueData["name"]}! Your contribution helps other users know how busy it is.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _refreshData() async {
    HapticFeedback.lightImpact();
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Venue data updated'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Header with image carousel and navigation
            VenueHeaderWidget(
              venue: _venueData,
              isFavorite: _isFavorite,
              onFavoriteToggle: _toggleFavorite,
              onShare: _shareVenue,
            ),

            // Venue information
            SliverToBoxAdapter(
              child: VenueInfoWidget(venue: _venueData),
            ),

            // Real-time crowd indicator
            SliverToBoxAdapter(
              child: CrowdIndicatorWidget(venue: _venueData),
            ),

            // Venue details card
            SliverToBoxAdapter(
              child: VenueDetailsCardWidget(venue: _venueData),
            ),

            // Live updates section
            SliverToBoxAdapter(
              child: LiveUpdatesWidget(updates: _liveUpdates),
            ),

            // Tonight's events
            SliverToBoxAdapter(
              child: EventsListWidget(events: _tonightEvents),
            ),

            // Bottom padding for action buttons
            SliverToBoxAdapter(
              child: SizedBox(height: 12.h),
            ),
          ],
        ),
      ),

      // Bottom action buttons
      bottomNavigationBar: ActionButtonsWidget(
        venue: _venueData,
        onCheckIn: _checkIn,
      ),
    );
  }
}
