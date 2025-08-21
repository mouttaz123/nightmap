import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Filter bottom sheet for venue type selection
/// Allows users to filter venues by type with real-time map updates
class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.selectedFilters,
    this.onFiltersChanged,
  });

  final Set<String> selectedFilters;
  final Function(Set<String>)? onFiltersChanged;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late Set<String> _selectedFilters;

  final List<Map<String, dynamic>> _filterOptions = [
    {
      'id': 'bar',
      'name': 'Bars',
      'icon': 'local_bar',
      'description': 'Cocktail bars, sports bars, pubs',
    },
    {
      'id': 'club',
      'name': 'Nightclubs',
      'icon': 'nightlife',
      'description': 'Dance clubs, music venues',
    },
    {
      'id': 'restaurant',
      'name': 'Restaurants',
      'icon': 'restaurant',
      'description': 'Late-night dining, food spots',
    },
    {
      'id': 'lounge',
      'name': 'Lounges',
      'icon': 'weekend',
      'description': 'Upscale lounges, rooftop bars',
    },
    {
      'id': 'brewery',
      'name': 'Breweries',
      'icon': 'sports_bar',
      'description': 'Craft breweries, beer gardens',
    },
    {
      'id': 'karaoke',
      'name': 'Karaoke',
      'icon': 'mic',
      'description': 'Karaoke bars, singing venues',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilters = Set.from(widget.selectedFilters);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHandle(),
          _buildHeader(),
          _buildFilterOptions(),
          _buildActionButtons(),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 2.h),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      margin: EdgeInsets.only(top: 1.h),
      width: 10.w,
      height: 0.5.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          Text(
            'Filter Venues',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedFilters.clear();
              });
            },
            child: Text(
              'Clear All',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOptions() {
    return Flexible(
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: _filterOptions.length,
        separatorBuilder: (context, index) => SizedBox(height: 1.h),
        itemBuilder: (context, index) {
          final option = _filterOptions[index];
          final isSelected = _selectedFilters.contains(option['id']);

          return Card(
            elevation: isSelected ? 4 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(
                      color: AppTheme.lightTheme.colorScheme.secondary,
                      width: 2)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedFilters.remove(option['id']);
                  } else {
                    _selectedFilters.add(option['id']);
                  }
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: EdgeInsets.all(3.w),
                child: Row(
                  children: [
                    Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.lightTheme.colorScheme.secondary
                                .withValues(alpha: 0.1)
                            : AppTheme.lightTheme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.lightTheme.colorScheme.secondary
                              : AppTheme.lightTheme.dividerColor,
                        ),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: option['icon'] as String,
                          color: isSelected
                              ? AppTheme.lightTheme.colorScheme.secondary
                              : AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                          size: 24,
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option['name'] as String,
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppTheme.lightTheme.colorScheme.secondary
                                  : null,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            option['description'] as String,
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      CustomIconWidget(
                        iconName: 'check_circle',
                        color: AppTheme.lightTheme.colorScheme.secondary,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                widget.onFiltersChanged?.call(_selectedFilters);
                Navigator.pop(context);
              },
              child: Text('Apply Filters (${_selectedFilters.length})'),
            ),
          ),
        ],
      ),
    );
  }
}
