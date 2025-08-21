import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

enum SortOption {
  recentlyAdded,
  alphabetical,
  distance,
  lastVisited,
}

class FavoritesSortOptions extends StatelessWidget {
  final SortOption selectedOption;
  final ValueChanged<SortOption> onOptionChanged;

  const FavoritesSortOptions({
    super.key,
    required this.selectedOption,
    required this.onOptionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'sort',
            color: theme.textTheme.bodySmall?.color,
            size: 5.w,
          ),
          SizedBox(width: 2.w),
          Text(
            'Sort by:',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SortOption.values.map((option) {
                  final isSelected = option == selectedOption;
                  return Padding(
                    padding: EdgeInsets.only(right: 2.w),
                    child: FilterChip(
                      label: Text(_getSortOptionLabel(option)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          HapticFeedback.lightImpact();
                          onOptionChanged(option);
                        }
                      },
                      backgroundColor: colorScheme.surface,
                      selectedColor: colorScheme.primary.withValues(alpha: 0.1),
                      checkmarkColor: colorScheme.primary,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? colorScheme.primary
                            : theme.textTheme.bodySmall?.color,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outline.withValues(alpha: 0.3),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSortOptionLabel(SortOption option) {
    switch (option) {
      case SortOption.recentlyAdded:
        return 'Recently Added';
      case SortOption.alphabetical:
        return 'A-Z';
      case SortOption.distance:
        return 'Distance';
      case SortOption.lastVisited:
        return 'Last Visited';
    }
  }
}
