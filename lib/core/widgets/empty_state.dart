import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Empty state widget for lists and collections.
/// Shows when there's no data to display.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.iconSize = 80,
    this.compact = false,
  });

  /// Title text.
  final String? title;

  /// Description message.
  final String? message;

  /// Icon to display.
  final IconData? icon;

  /// Label for the action button.
  final String? actionLabel;

  /// Callback when action button is pressed.
  final VoidCallback? onAction;

  /// Size of the icon.
  final double iconSize;

  /// Whether to use compact layout (for smaller spaces).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (compact) {
      return _buildCompact(theme);
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? Icons.inbox_outlined,
              size: iconSize,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            if (title != null) ...[
              const SizedBox(height: 16),
              Text(
                title!,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.8,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompact(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon ?? Icons.inbox_outlined,
            size: 24,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              message ?? title ?? 'Sin elementos',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Preset empty states for common scenarios.
class EmptyStatePresets {
  EmptyStatePresets._();

  /// Empty feed state.
  static EmptyState feed({VoidCallback? onRefresh}) => EmptyState(
    title: 'Tu feed está vacío',
    message: 'Sigue a otros usuarios para ver su contenido aquí.',
    icon: Icons.dynamic_feed_outlined,
    actionLabel: onRefresh != null ? 'Actualizar' : null,
    onAction: onRefresh,
  );

  /// No matches state.
  static EmptyState matches({VoidCallback? onDiscover}) => EmptyState(
    title: 'Sin matches todavía',
    message: 'Sigue deslizando para encontrar conexiones.',
    icon: Icons.favorite_border,
    actionLabel: onDiscover != null ? 'Descubrir' : null,
    onAction: onDiscover,
  );

  /// Empty chat list state.
  static EmptyState chats({VoidCallback? onDiscover}) => EmptyState(
    title: 'Sin conversaciones',
    message: 'Cuando hagas match con alguien, podrás chatear aquí.',
    icon: Icons.chat_bubble_outline,
    actionLabel: onDiscover != null ? 'Descubrir' : null,
    onAction: onDiscover,
  );

  /// No notifications state.
  static const EmptyState notifications = EmptyState(
    title: 'Sin notificaciones',
    message: 'Aquí verás actualizaciones sobre tu actividad.',
    icon: Icons.notifications_none_outlined,
  );

  /// Search no results state.
  static const EmptyState searchNoResults = EmptyState(
    title: 'Sin resultados',
    message: 'Intenta con otros términos de búsqueda.',
    icon: Icons.search_off_outlined,
  );

  /// No photos state.
  static EmptyState photos({VoidCallback? onAdd}) => EmptyState(
    title: 'Sin fotos',
    message: 'Añade fotos a tu perfil.',
    icon: Icons.add_photo_alternate_outlined,
    actionLabel: onAdd != null ? 'Añadir foto' : null,
    onAction: onAdd,
  );
}
