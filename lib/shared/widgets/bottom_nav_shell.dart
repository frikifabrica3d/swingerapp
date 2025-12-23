import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';

/// Shell widget providing bottom navigation for main app sections.
/// Wraps content pages and maintains navigation state.
class BottomNavShell extends ConsumerStatefulWidget {
  const BottomNavShell({
    super.key,
    required this.child,
    required this.location,
  });

  /// Current page content.
  final Widget child;

  /// Current route location for determining active tab.
  final String location;

  @override
  ConsumerState<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends ConsumerState<BottomNavShell> {
  /// Get current tab index based on location.
  int get _currentIndex {
    final location = widget.location;

    // Match location to tab index
    if (location.startsWith('/feed') || location == '/') {
      return 0; // Home/Feed
    } else if (location.startsWith('/discovery')) {
      return 1; // Discovery (Tinder mode)
    } else if (location.startsWith('/matches') ||
        location.startsWith('/chat')) {
      return 2; // Matches/Chat
    } else if (location.startsWith('/notifications')) {
      return 3; // Notifications
    } else if (location.startsWith('/profile')) {
      return 4; // Profile
    }

    return 0; // Default to home
  }

  /// Handle tab selection.
  void _onTabSelected(int index) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/discovery');
        break;
      case 2:
        context.go('/matches');
        break;
      case 3:
        context.go('/notifications');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outlineVariant,
              width: 0.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          height: AppConstants.bottomNavHeight,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Feed',
              tooltip: 'Feed',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Discovery',
              tooltip: 'Discovery',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Matches',
              tooltip: 'Matches',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'Notificaciones',
              tooltip: 'Notificaciones',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
              tooltip: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}

/// ShellRoute wrapper for GoRouter.
/// Use this with GoRouter's ShellRoute for persistent bottom nav.
///
/// Example usage in router:
/// ```dart
/// ShellRoute(
///   builder: (context, state, child) => BottomNavShellWrapper(
///     location: state.uri.path,
///     child: child,
///   ),
///   routes: [
///     GoRoute(path: '/', builder: (_, __) => const HomeFeedPage()),
///     GoRoute(path: '/discovery', builder: (_, __) => const DiscoveryPage()),
///     // ... more routes
///   ],
/// )
/// ```
class BottomNavShellWrapper extends StatelessWidget {
  const BottomNavShellWrapper({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BottomNavShell(location: location, child: child);
  }
}

/// Tab configuration for bottom navigation.
/// Used to define tabs dynamically if needed.
class NavTab {
  const NavTab({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int? badge; // For notification badges

  NavigationDestination toDestination() {
    return NavigationDestination(
      icon: badge != null && badge! > 0
          ? Badge(
              label: Text(badge! > 99 ? '99+' : badge.toString()),
              child: Icon(icon),
            )
          : Icon(icon),
      selectedIcon: badge != null && badge! > 0
          ? Badge(
              label: Text(badge! > 99 ? '99+' : badge.toString()),
              child: Icon(selectedIcon),
            )
          : Icon(selectedIcon),
      label: label,
      tooltip: label,
    );
  }
}

/// Default navigation tabs.
const List<NavTab> defaultNavTabs = [
  NavTab(
    path: '/',
    label: 'Feed',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  NavTab(
    path: '/discovery',
    label: 'Discovery',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
  ),
  NavTab(
    path: '/matches',
    label: 'Matches',
    icon: Icons.favorite_border,
    selectedIcon: Icons.favorite,
  ),
  NavTab(
    path: '/notifications',
    label: 'Notificaciones',
    icon: Icons.notifications_outlined,
    selectedIcon: Icons.notifications,
  ),
  NavTab(
    path: '/profile',
    label: 'Perfil',
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
  ),
];
