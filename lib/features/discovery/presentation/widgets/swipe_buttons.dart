// =============================================================================
// SWIPE BUTTONS WIDGET
// =============================================================================
// Action buttons for swiping (nope, superlike, like).
// =============================================================================

import 'package:flutter/material.dart';

/// Action buttons for the discovery deck.
class SwipeButtons extends StatelessWidget {
  const SwipeButtons({
    super.key,
    required this.onNope,
    required this.onLike,
    this.onSuperlike,
    this.onUndo,
    this.canLike = true,
    this.canSuperlike = false,
    this.canUndo = false,
    this.isLoading = false,
  });

  final VoidCallback onNope;
  final VoidCallback onLike;
  final VoidCallback? onSuperlike;
  final VoidCallback? onUndo;
  final bool canLike;
  final bool canSuperlike;
  final bool canUndo;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Undo button (small, optional)
          if (onUndo != null)
            _SwipeActionButton(
              icon: Icons.replay,
              color: Colors.amber,
              size: 44,
              onPressed: canUndo ? onUndo : null,
              tooltip: 'Deshacer',
            ),

          // Nope button
          _SwipeActionButton(
            icon: Icons.close,
            color: Colors.red,
            size: 56,
            onPressed: isLoading ? null : onNope,
            tooltip: 'No me gusta',
          ),

          // Superlike button (optional)
          if (onSuperlike != null)
            _SwipeActionButton(
              icon: Icons.star,
              color: Colors.blue,
              size: 48,
              onPressed: canSuperlike ? onSuperlike : null,
              tooltip: 'Super Like',
            ),

          // Like button
          _SwipeActionButton(
            icon: Icons.favorite,
            color: Colors.green,
            size: 56,
            onPressed: isLoading || !canLike ? null : onLike,
            tooltip: 'Me gusta',
          ),
        ],
      ),
    );
  }
}

class _SwipeActionButton extends StatelessWidget {
  const _SwipeActionButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;
    final effectiveColor = isDisabled ? Colors.grey : color;

    return Tooltip(
      message: tooltip ?? '',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: effectiveColor.withValues(alpha: isDisabled ? 0.1 : 0.15),
          border: Border.all(
            color: effectiveColor.withValues(alpha: isDisabled ? 0.2 : 0.4),
            width: 2,
          ),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: effectiveColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Center(
              child: Icon(icon, color: effectiveColor, size: size * 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating action button style for swipe actions
class SwipeFloatingButton extends StatelessWidget {
  const SwipeFloatingButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.size = 56,
    this.tooltip,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      backgroundColor: color,
      onPressed: onPressed,
      tooltip: tooltip,
      child: Icon(icon, color: Colors.white),
    );
  }
}
