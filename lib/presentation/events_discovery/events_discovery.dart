import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/empty_events_state.dart';
import './widgets/event_card.dart';
import './widgets/event_category_chip.dart';
import './widgets/events_search_bar.dart';
import './widgets/time_filter_segment.dart';

class EventsDiscovery extends StatefulWidget {
  const EventsDiscovery({super.key});

  @override
  State<EventsDiscovery> createState() => _EventsDiscoveryState();
}

class _EventsDiscoveryState extends State<EventsDiscovery>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTimeFilter = 0; // 0: Tonight, 1: This Weekend
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _showMapView = false;

  final List<String> _categories = [
    'All',
    'Live Music',
    'DJ Sets',
    'Happy Hour',
    'Special Events',
    'Comedy',
    'Karaoke'
  ];

  final List<Map<String, dynamic>> _mockEvents = [
    {
      "id": 1,
      "title": "Friday Night Live: Electric Vibes",
      "venue": "The Underground Club",
      "time": "9:00 PM - 2:00 AM",
      "distance": "0.3 mi",
      "crowdPrediction": "high",
      "ticketStatus": "available",
      "category": "DJ Sets",
      "image":
          "https://images.pexels.com/photos/1763075/pexels-photo-1763075.jpeg?auto=compress&cs=tinysrgb&w=800",
      "price": "\$15",
      "description":
          "Get ready for an electrifying night of non-stop beats and incredible energy.",
      "timeFilter": "tonight"
    },
    {
      "id": 2,
      "title": "Acoustic Sessions: Indie Night",
      "venue": "Rooftop Lounge",
      "time": "7:30 PM - 11:00 PM",
      "distance": "0.8 mi",
      "crowdPrediction": "medium",
      "ticketStatus": "limited",
      "category": "Live Music",
      "image":
          "https://images.pexels.com/photos/1190298/pexels-photo-1190298.jpeg?auto=compress&cs=tinysrgb&w=800",
      "price": "\$12",
      "description":
          "Intimate acoustic performances featuring local indie artists.",
      "timeFilter": "tonight"
    },
    {
      "id": 3,
      "title": "Happy Hour Specials",
      "venue": "Downtown Sports Bar",
      "time": "5:00 PM - 8:00 PM",
      "distance": "1.2 mi",
      "crowdPrediction": "low",
      "ticketStatus": "available",
      "category": "Happy Hour",
      "image":
          "https://images.pexels.com/photos/1267320/pexels-photo-1267320.jpeg?auto=compress&cs=tinysrgb&w=800",
      "price": "Free",
      "description":
          "Half-price drinks and appetizers with live sports on big screens.",
      "timeFilter": "tonight"
    },
    {
      "id": 4,
      "title": "Saturday Night Fever: Retro Dance",
      "venue": "Neon Nights Club",
      "time": "10:00 PM - 3:00 AM",
      "distance": "0.5 mi",
      "crowdPrediction": "high",
      "ticketStatus": "available",
      "category": "DJ Sets",
      "image":
          "https://images.pexels.com/photos/2747449/pexels-photo-2747449.jpeg?auto=compress&cs=tinysrgb&w=800",
      "price": "\$20",
      "description": "Dance the night away to classic hits and retro beats.",
      "timeFilter": "weekend"
    },
    {
      "id": 5,
      "title": "Comedy Night: Stand-Up Showcase",
      "venue": "Laugh Track Comedy Club",
      "time": "8:00 PM - 10:30 PM",
      "distance": "1.5 mi",
      "crowdPrediction": "medium",
      "ticketStatus": "available",
      "category": "Comedy",
      "image":
          "https://images.pexels.com/photos/713149/pexels-photo-713149.jpeg?auto=compress&cs=tinysrgb&w=800",
      "price": "\$18",
      "description":
          "Hilarious stand-up comedy featuring both local and touring comedians.",
      "timeFilter": "weekend"
    },
    {
      "id": 6,
      "title": "Karaoke Championship Finals",
      "venue": "Sing-Along Pub",
      "time": "9:00 PM - 1:00 AM",
      "distance": "0.7 mi",
      "crowdPrediction": "high",
      "ticketStatus": "limited",
      "category": "Karaoke",
      "image":
          "https://images.pexels.com/photos/167636/pexels-photo-167636.jpeg?auto=compress&cs=tinysrgb&w=800",
      "price": "\$10",
      "description":
          "The ultimate karaoke showdown with amazing prizes for winners.",
      "timeFilter": "weekend"
    }
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredEvents {
    return _mockEvents.where((event) {
      // Time filter
      final timeMatch = _selectedTimeFilter == 0
          ? event['timeFilter'] == 'tonight'
          : event['timeFilter'] == 'weekend';

      // Category filter
      final categoryMatch =
          _selectedCategory == 'All' || event['category'] == _selectedCategory;

      // Search filter
      final searchMatch = _searchQuery.isEmpty ||
          (event['title'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (event['venue'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      return timeMatch && categoryMatch && searchMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildTabBar(context),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPlaceholderTab('Map View'),
                _buildEventsTab(context),
                _buildPlaceholderTab('Favorites'),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      backgroundColor: colorScheme.surface,
      elevation: 0,
      title: Text(
        'Events Discovery',
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: CustomIconWidget(
            iconName: 'tune',
            color: colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            _showFilterBottomSheet(context);
          },
          tooltip: 'Filter events',
        ),
        IconButton(
          icon: CustomIconWidget(
            iconName: _showMapView ? 'list' : 'map',
            color: colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            setState(() {
              _showMapView = !_showMapView;
            });
          },
          tooltip: _showMapView ? 'List view' : 'Map view',
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'Map'),
          Tab(text: 'Events'),
          Tab(text: 'Favorites'),
        ],
      ),
    );
  }

  Widget _buildEventsTab(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: Column(
        children: [
          EventsSearchBar(
            onSearchChanged: (query) {
              setState(() {
                _searchQuery = query;
              });
            },
            onVoiceSearch: _handleVoiceSearch,
          ),
          TimeFilterSegment(
            selectedIndex: _selectedTimeFilter,
            onSelectionChanged: (index) {
              setState(() {
                _selectedTimeFilter = index;
              });
            },
          ),
          _buildCategoryChips(context),
          Expanded(
            child: _buildEventsList(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context) {
    return Container(
      height: 6.h,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return EventCategoryChip(
            label: category,
            isSelected: _selectedCategory == category,
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildEventsList(BuildContext context) {
    final filteredEvents = _filteredEvents;

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (filteredEvents.isEmpty) {
      return EmptyEventsState(
        onAdjustFilters: () => _showFilterBottomSheet(context),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(bottom: 10.h),
      itemCount: filteredEvents.length,
      itemBuilder: (context, index) {
        final event = filteredEvents[index];
        return EventCard(
          event: event,
          onTap: () => _navigateToEventDetails(event),
          onAddToCalendar: () => _addToCalendar(event),
          onShare: () => _shareEvent(event),
        );
      },
    );
  }

  Widget _buildPlaceholderTab(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'construction',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: 64,
          ),
          SizedBox(height: 2.h),
          Text(
            '$title Coming Soon',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    final theme = Theme.of(context);

    return FloatingActionButton.extended(
      onPressed: () {
        HapticFeedback.lightImpact();
        _showAddEventDialog(context);
      },
      icon: CustomIconWidget(
        iconName: 'add',
        color: theme.floatingActionButtonTheme.foregroundColor ?? Colors.white,
        size: 24,
      ),
      label: Text(
        'Add Event',
        style: theme.textTheme.labelLarge?.copyWith(
          color:
              theme.floatingActionButtonTheme.foregroundColor ?? Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
    });

    // Simulate network request
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });
  }

  void _handleVoiceSearch() {
    HapticFeedback.lightImpact();
    // TODO: Implement voice search functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice search feature coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _navigateToEventDetails(Map<String, dynamic> event) {
    Navigator.pushNamed(context, '/venue-details');
  }

  void _addToCalendar(Map<String, dynamic> event) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${event['title']}" to calendar'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareEvent(Map<String, dynamic> event) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Shared "${event['title']}"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFilterBottomSheet(context),
    );
  }

  Widget _buildFilterBottomSheet(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 10.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Events',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Distance Radius',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Slider(
                    value: 5.0,
                    min: 1.0,
                    max: 25.0,
                    divisions: 24,
                    label: '5 miles',
                    onChanged: (value) {
                      // TODO: Implement distance filter
                    },
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Price Range',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  RangeSlider(
                    values: const RangeValues(0, 50),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    labels: const RangeLabels('\$0', '\$50'),
                    onChanged: (values) {
                      // TODO: Implement price filter
                    },
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Venue Type',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Wrap(
                    spacing: 2.w,
                    runSpacing: 1.h,
                    children: ['Bars', 'Clubs', 'Restaurants', 'Lounges']
                        .map((type) => FilterChip(
                              label: Text(type),
                              selected: false,
                              onSelected: (selected) {
                                // TODO: Implement venue type filter
                              },
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEventDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Event'),
        content: const Text(
          'This feature is available for venue owners. Please contact support to get access to event creation tools.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
