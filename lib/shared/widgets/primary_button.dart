import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// Primary button style for the application.
/// Consistent styling for main action buttons.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.fullWidth = true,
    this.size = PrimaryButtonSize.medium,
    this.style = PrimaryButtonStyle.filled,
  });

  /// Button label text.
  final String label;

  /// Callback when button is pressed.
  final VoidCallback? onPressed;

  /// Whether to show loading indicator.
  final bool isLoading;

  /// Whether button is enabled.
  final bool isEnabled;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether button should expand to full width.
  final bool fullWidth;

  /// Button size variant.
  final PrimaryButtonSize size;

  /// Button style variant.
  final PrimaryButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveOnPressed = isEnabled && !isLoading ? onPressed : null;

    final buttonChild = _buildChild(theme);

    Widget button;

    switch (style) {
      case PrimaryButtonStyle.filled:
        button = icon != null && !isLoading
            ? FilledButton.icon(
                onPressed: effectiveOnPressed,
                icon: Icon(icon, size: _iconSize),
                label: buttonChild,
                style: _buttonStyle(theme),
              )
            : FilledButton(
                onPressed: effectiveOnPressed,
                style: _buttonStyle(theme),
                child: buttonChild,
              );
        break;

      case PrimaryButtonStyle.tonal:
        button = icon != null && !isLoading
            ? FilledButton.tonalIcon(
                onPressed: effectiveOnPressed,
                icon: Icon(icon, size: _iconSize),
                label: buttonChild,
                style: _buttonStyle(theme),
              )
            : FilledButton.tonal(
                onPressed: effectiveOnPressed,
                style: _buttonStyle(theme),
                child: buttonChild,
              );
        break;

      case PrimaryButtonStyle.outlined:
        button = icon != null && !isLoading
            ? OutlinedButton.icon(
                onPressed: effectiveOnPressed,
                icon: Icon(icon, size: _iconSize),
                label: buttonChild,
                style: _buttonStyle(theme),
              )
            : OutlinedButton(
                onPressed: effectiveOnPressed,
                style: _buttonStyle(theme),
                child: buttonChild,
              );
        break;

      case PrimaryButtonStyle.text:
        button = icon != null && !isLoading
            ? TextButton.icon(
                onPressed: effectiveOnPressed,
                icon: Icon(icon, size: _iconSize),
                label: buttonChild,
                style: _buttonStyle(theme),
              )
            : TextButton(
                onPressed: effectiveOnPressed,
                style: _buttonStyle(theme),
                child: buttonChild,
              );
        break;
    }

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  Widget _buildChild(ThemeData theme) {
    if (isLoading) {
      return SizedBox(
        height: _loadingSize,
        width: _loadingSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            style == PrimaryButtonStyle.outlined ||
                    style == PrimaryButtonStyle.text
                ? theme.colorScheme.primary
                : theme.colorScheme.onPrimary,
          ),
        ),
      );
    }

    return Text(label);
  }

  ButtonStyle _buttonStyle(ThemeData theme) {
    return ButtonStyle(
      padding: WidgetStatePropertyAll(_padding),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
      ),
      minimumSize: WidgetStatePropertyAll(_minimumSize),
    );
  }

  EdgeInsets get _padding {
    switch (size) {
      case PrimaryButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case PrimaryButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
      case PrimaryButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    }
  }

  Size get _minimumSize {
    switch (size) {
      case PrimaryButtonSize.small:
        return const Size(64, 36);
      case PrimaryButtonSize.medium:
        return const Size(88, 44);
      case PrimaryButtonSize.large:
        return const Size(100, 52);
    }
  }

  double get _iconSize {
    switch (size) {
      case PrimaryButtonSize.small:
        return 16;
      case PrimaryButtonSize.medium:
        return 20;
      case PrimaryButtonSize.large:
        return 24;
    }
  }

  double get _loadingSize {
    switch (size) {
      case PrimaryButtonSize.small:
        return 16;
      case PrimaryButtonSize.medium:
        return 20;
      case PrimaryButtonSize.large:
        return 24;
    }
  }
}

/// Button size variants.
enum PrimaryButtonSize { small, medium, large }

/// Button style variants.
enum PrimaryButtonStyle { filled, tonal, outlined, text }
