import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/favorite_event_card.dart';
import './widgets/favorite_venue_card.dart';
import './widgets/favorites_empty_state.dart';
import './widgets/favorites_search_bar.dart';
import './widgets/favorites_sort_options.dart';

class FavoritesList extends StatefulWidget {
  const FavoritesList({super.key});

  @override
  State<FavoritesList> createState() => _FavoritesListState();
}

class _FavoritesListState extends State<FavoritesList>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  SortOption _selectedSortOption = SortOption.recentlyAdded;
  String _searchQuery = '';
  bool _isRefreshing = false;

  // Mock data for favorite venues
  final List<Map<String, dynamic>> _favoriteVenues = [
    {
      "id": 1,
      "name": "The Rooftop Lounge",
      "image":
          "https://images.pexels.com/photos/1267320/pexels-photo-1267320.jpeg",
      "distance": "0.3 mi",
      "status": "Open",
      "crowdLevel": "Medium",
      "lastVisit": "2 days ago",
      "dateAdded": DateTime.now().subtract(const Duration(days: 5)),
    },
    {
      "id": 2,
      "name": "Neon Nights Club",
      "image":
          "https://images.pexels.com/photos/2747449/pexels-photo-2747449.jpeg",
      "distance": "0.7 mi",
      "status": "Closed",
      "crowdLevel": "High",
      "lastVisit": "1 week ago",
      "dateAdded": DateTime.now().subtract(const Duration(days: 12)),
    },
    {
      "id": 3,
      "name": "Craft Beer Garden",
      "image":
          "https://images.pexels.com/photos/1267697/pexels-photo-1267697.jpeg",
      "distance": "1.2 mi",
      "status": "Open",
      "crowdLevel": "Low",
      "lastVisit": "3 days ago",
      "dateAdded": DateTime.now().subtract(const Duration(days: 8)),
    },
    {
      "id": 4,
      "name": "Downtown Sports Bar",
      "image":
          "https://images.pexels.com/photos/274192/pexels-photo-274192.jpeg",
      "distance": "0.5 mi",
      "status": "Closing Soon",
      "crowdLevel": "Medium",
      "lastVisit": "Yesterday",
      "dateAdded": DateTime.now().subtract(const Duration(days: 3)),
    },
  ];

  // Mock data for favorite events
  final List<Map<String, dynamic>> _favoriteEvents = [
    {
      "id": 1,
      "title": "Friday Night DJ Set",
      "image":
          "https://images.pexels.com/photos/1763075/pexels-photo-1763075.jpeg",
      "venue": "The Rooftop Lounge",
      "date": "Aug 23",
      "time": "9:00 PM",
      "price": "\$15",
      "dateTime": "2025-08-23T21:00:00",
      "dateAdded": DateTime.now().subtract(const Duration(days: 2)),
    },
    {
      "id": 2,
      "title": "Live Jazz Night",
      "image":
          "https://images.pexels.com/photos/1105666/pexels-photo-1105666.jpeg",
      "venue": "Blue Note Cafe",
      "date": "Aug 25",
      "time": "8:00 PM",
      "price": "\$20",
      "dateTime": "2025-08-25T20:00:00",
      "dateAdded": DateTime.now().subtract(const Duration(days: 7)),
    },
    {
      "id": 3,
      "title": "Weekend Dance Party",
      "image":
          "https://images.pexels.com/photos/1540406/pexels-photo-1540406.jpeg",
      "venue": "Neon Nights Club",
      "date": "Aug 24",
      "time": "10:00 PM",
      "price": "\$25",
      "dateTime": "2025-08-24T22:00:00",
      "dateAdded": DateTime.now().subtract(const Duration(days: 4)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredVenues {
    var venues = List<Map<String, dynamic>>.from(_favoriteVenues);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      venues = venues.where((venue) {
        final name = (venue["name"] as String).toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query);
      }).toList();
    }

    // Apply sorting
    switch (_selectedSortOption) {
      case SortOption.recentlyAdded:
        venues.sort((a, b) =>
            (b["dateAdded"] as DateTime).compareTo(a["dateAdded"] as DateTime));
        break;
      case SortOption.alphabetical:
        venues.sort(
            (a, b) => (a["name"] as String).compareTo(b["name"] as String));
        break;
      case SortOption.distance:
        venues.sort((a, b) {
          final distanceA = double.parse(
              (a["distance"] as String).replaceAll(RegExp(r'[^0-9.]'), ''));
          final distanceB = double.parse(
              (b["distance"] as String).replaceAll(RegExp(r'[^0-9.]'), ''));
          return distanceA.compareTo(distanceB);
        });
        break;
      case SortOption.lastVisited:
        // Simple sorting by last visit text (in real app, would use actual dates)
        venues.sort((a, b) =>
            (a["lastVisit"] as String).compareTo(b["lastVisit"] as String));
        break;
    }

    return venues;
  }

  List<Map<String, dynamic>> get _filteredEvents {
    var events = List<Map<String, dynamic>>.from(_favoriteEvents);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      events = events.where((event) {
        final title = (event["title"] as String).toLowerCase();
        final venue = (event["venue"] as String).toLowerCase();
        final query = _searchQuery.toLowerCase();
        return title.contains(query) || venue.contains(query);
      }).toList();
    }

    // Apply sorting
    switch (_selectedSortOption) {
      case SortOption.recentlyAdded:
        events.sort((a, b) =>
            (b["dateAdded"] as DateTime).compareTo(a["dateAdded"] as DateTime));
        break;
      case SortOption.alphabetical:
        events.sort(
            (a, b) => (a["title"] as String).compareTo(b["title"] as String));
        break;
      case SortOption.distance:
        // For events, sort by event date instead
        events.sort((a, b) => DateTime.parse(a["dateTime"] as String)
            .compareTo(DateTime.parse(b["dateTime"] as String)));
        break;
      case SortOption.lastVisited:
        // For events, sort by event date
        events.sort((a, b) => DateTime.parse(a["dateTime"] as String)
            .compareTo(DateTime.parse(b["dateTime"] as String)));
        break;
    }

    return events;
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isRefreshing = false;
    });

    HapticFeedback.lightImpact();
  }

  void _handleVenueDelete(Map<String, dynamic> venue) {
    setState(() {
      _favoriteVenues.removeWhere((v) => v["id"] == venue["id"]);
    });
  }

  void _handleEventDelete(Map<String, dynamic> event) {
    setState(() {
      _favoriteEvents.removeWhere((e) => e["id"] == event["id"]);
    });
  }

  void _handleShare(Map<String, dynamic> item, String type) {
    // TODO: Implement native sharing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing ${item["name"] ?? item["title"]}...'),
      ),
    );
  }

  void _handleDirections(Map<String, dynamic> venue) {
    // TODO: Implement navigation integration
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening directions to ${venue["name"]}...'),
      ),
    );
  }

  void _handleAddToCalendar(Map<String, dynamic> event) {
    // TODO: Implement calendar integration
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Adding ${event["title"]} to calendar...'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 0,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back_ios_new',
            color: theme.appBarTheme.foregroundColor,
            size: 6.w,
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Favorites',
          style: theme.appBarTheme.titleTextStyle,
        ),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'search',
              color: theme.appBarTheme.foregroundColor,
              size: 6.w,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              // Focus search bar
            },
            tooltip: 'Search favorites',
          ),
          SizedBox(width: 2.w),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: colorScheme.primary,
          unselectedLabelColor: theme.textTheme.bodySmall?.color,
          indicatorColor: colorScheme.primary,
          indicatorWeight: 3,
          labelStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          tabs: const [
            Tab(text: 'Venues'),
            Tab(text: 'Events'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          FavoritesSearchBar(
            hintText: _tabController.index == 0
                ? 'Search venues...'
                : 'Search events...',
            controller: _searchController,
            onChanged: (query) {
              setState(() {
                _searchQuery = query;
              });
            },
            onClear: () {
              setState(() {
                _searchQuery = '';
              });
            },
          ),

          // Sort Options
          FavoritesSortOptions(
            selectedOption: _selectedSortOption,
            onOptionChanged: (option) {
              setState(() {
                _selectedSortOption = option;
              });
            },
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Venues Tab
                _buildVenuesTab(),

                // Events Tab
                _buildEventsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVenuesTab() {
    final filteredVenues = _filteredVenues;

    if (filteredVenues.isEmpty && _searchQuery.isEmpty) {
      return FavoritesEmptyState(
        type: 'venues',
        onDiscoverPressed: () {
          Navigator.pushNamed(context, '/map-view');
        },
      );
    }

    if (filteredVenues.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'search_off',
              color: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.color
                  ?.withValues(alpha: 0.5),
              size: 15.w,
            ),
            SizedBox(height: 2.h),
            Text(
              'No venues found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Try adjusting your search terms',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: Theme.of(context).colorScheme.primary,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filteredVenues.length,
        itemBuilder: (context, index) {
          final venue = filteredVenues[index];
          return FavoriteVenueCard(
            venue: venue,
            onTap: () {
              Navigator.pushNamed(context, '/venue-details');
            },
            onDelete: () => _handleVenueDelete(venue),
            onShare: () => _handleShare(venue, 'venue'),
            onDirections: () => _handleDirections(venue),
          );
        },
      ),
    );
  }

  Widget _buildEventsTab() {
    final filteredEvents = _filteredEvents;

    if (filteredEvents.isEmpty && _searchQuery.isEmpty) {
      return FavoritesEmptyState(
        type: 'events',
        onDiscoverPressed: () {
          Navigator.pushNamed(context, '/events-discovery');
        },
      );
    }

    if (filteredEvents.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'search_off',
              color: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.color
                  ?.withValues(alpha: 0.5),
              size: 15.w,
            ),
            SizedBox(height: 2.h),
            Text(
              'No events found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Try adjusting your search terms',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: Theme.of(context).colorScheme.primary,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filteredEvents.length,
        itemBuilder: (context, index) {
          final event = filteredEvents[index];
          return FavoriteEventCard(
            event: event,
            onTap: () {
              Navigator.pushNamed(context, '/events-discovery');
            },
            onDelete: () => _handleEventDelete(event),
            onShare: () => _handleShare(event, 'event'),
            onAddToCalendar: () => _handleAddToCalendar(event),
          );
        },
      ),
    );
  }
}
