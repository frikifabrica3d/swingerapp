import 'package:flutter/material.dart';

/// Chip widget for selecting interests.
class InterestChip extends StatelessWidget {
  const InterestChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurface,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.check_circle,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pre-defined list of interests for the app.
class InterestsList {
  InterestsList._();

  static const List<InterestItem> all = [
    InterestItem('travel', 'Travel', Icons.flight),
    InterestItem('music', 'Music', Icons.music_note),
    InterestItem('movies', 'Movies', Icons.movie),
    InterestItem('sports', 'Sports', Icons.sports_soccer),
    InterestItem('fitness', 'Fitness', Icons.fitness_center),
    InterestItem('food', 'Food & Dining', Icons.restaurant),
    InterestItem('art', 'Art', Icons.palette),
    InterestItem('reading', 'Reading', Icons.book),
    InterestItem('gaming', 'Gaming', Icons.games),
    InterestItem('photography', 'Photography', Icons.camera_alt),
    InterestItem('dancing', 'Dancing', Icons.nightlife),
    InterestItem('cooking', 'Cooking', Icons.kitchen),
    InterestItem('nature', 'Nature', Icons.park),
    InterestItem('technology', 'Technology', Icons.computer),
    InterestItem('fashion', 'Fashion', Icons.checkroom),
    InterestItem('nightlife', 'Nightlife', Icons.local_bar),
    InterestItem('adventure', 'Adventure', Icons.explore),
    InterestItem('wellness', 'Wellness', Icons.spa),
  ];

  static InterestItem? findById(String id) {
    try {
      return all.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }
}

/// Interest item with id, label, and optional icon.
class InterestItem {
  const InterestItem(this.id, this.label, [this.icon]);

  final String id;
  final String label;
  final IconData? icon;
}
