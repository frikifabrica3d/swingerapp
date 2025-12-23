import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Base scaffold for the application.
/// Provides consistent structure across all pages.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.showAppBar = true,
    this.showBackButton = true,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.backgroundColor,
    this.appBarBackgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
  });

  /// Main content of the page.
  final Widget body;

  /// Title text for the AppBar. Ignored if [titleWidget] is provided.
  final String? title;

  /// Custom widget for the AppBar title. Takes precedence over [title].
  final Widget? titleWidget;

  /// Actions for the AppBar.
  final List<Widget>? actions;

  /// Leading widget for the AppBar. Defaults to back button if applicable.
  final Widget? leading;

  /// Whether to show the AppBar.
  final bool showAppBar;

  /// Whether to show the back button automatically.
  final bool showBackButton;

  /// Floating action button.
  final Widget? floatingActionButton;

  /// Bottom navigation bar.
  final Widget? bottomNavigationBar;

  /// Drawer widget.
  final Widget? drawer;

  /// End drawer widget.
  final Widget? endDrawer;

  /// Background color for the scaffold.
  final Color? backgroundColor;

  /// Background color for the appBar.
  final Color? appBarBackgroundColor;

  /// Whether to resize body when keyboard appears.
  final bool resizeToAvoidBottomInset;

  /// Whether body extends behind bottom nav.
  final bool extendBody;

  /// Whether body extends behind appBar.
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: backgroundColor ?? theme.colorScheme.surface,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      appBar: showAppBar ? _buildAppBar(context, theme) : null,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      endDrawer: endDrawer,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeData theme) {
    final canPop = Navigator.of(context).canPop();

    return AppBar(
      backgroundColor: appBarBackgroundColor,
      title: titleWidget ?? (title != null ? Text(title!) : null),
      centerTitle: true,
      leading:
          leading ??
          (showBackButton && canPop
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : null),
      automaticallyImplyLeading: showBackButton,
      actions: actions,
    );
  }
}

/// Placeholder page for features in development.
/// Use this when a route needs a destination but the feature isn't ready.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.showBackButton = true,
    this.actionLabel,
    this.onAction,
  });

  /// Page title.
  final String title;

  /// Description message.
  final String? message;

  /// Icon to display.
  final IconData? icon;

  /// Whether to show back button.
  final bool showBackButton;

  /// Label for action button.
  final String? actionLabel;

  /// Callback for action button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      title: title,
      showBackButton: showBackButton,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon ?? Icons.construction_outlined,
                size: 80,
                color: theme.colorScheme.primary.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message ?? 'Esta función está en desarrollo.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
