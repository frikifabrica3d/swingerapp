# SwingerApp - Routing Documentation

## Overview

SwingerApp uses **GoRouter** for declarative navigation with:
- **ShellRoute** for persistent bottom navigation
- **Guards** for authentication and onboarding flow
- **Deep linking** support

---

## 1. Route Paths Reference

### Main Shell Routes (Bottom Navigation)

| Path | Name | Page | Description |
|------|------|------|-------------|
| `/` | home | HomeFeedPage | Main feed (Instagram mode) |
| `/discovery` | discovery | DiscoveryDeckPage | Swipe deck (Tinder mode) |
| `/matches` | matches | MatchesPage | Matches and chats |
| `/notifications` | notifications | NotificationsPage | User notifications |
| `/profile` | profile | MyProfilePage | Own profile |

### Auth Routes (Outside Shell)

| Path | Name | Page | Description |
|------|------|------|-------------|
| `/sign-in` | signIn | SignInPage | Login/Register |
| `/complete-profile` | completeProfile | CompleteProfilePage | Required fields |

### Onboarding Routes (Outside Shell)

| Path | Name | Page | Description |
|------|------|------|-------------|
| `/onboarding/start` | onboardingStart | OnboardingStartPage | Welcome |
| `/onboarding/photo` | onboardingPhoto | OnboardingPhotoPage | Avatar upload |
| `/onboarding/details` | onboardingDetails | OnboardingDetailsPage | Bio, gender |
| `/onboarding/interests` | onboardingInterests | OnboardingInterestsPage | Select interests |
| `/onboarding/location` | onboardingLocation | OnboardingLocationPage | Location setup |
| `/onboarding/done` | onboardingDone | OnboardingDonePage | Completion |

### Settings Routes (Outside Shell)

| Path | Name | Page | Description |
|------|------|------|-------------|
| `/settings` | settings | SettingsPage | Main settings |
| `/settings/privacy` | settingsPrivacy | PlaceholderPage | Privacy settings |
| `/settings/notifications` | settingsNotifications | PlaceholderPage | Notification prefs |
| `/settings/blocked` | settingsBlocked | PlaceholderPage | Blocked users |

### Content Routes (Outside Shell)

| Path | Name | Page | Description |
|------|------|------|-------------|
| `/edit-profile` | editProfile | PlaceholderPage | Edit profile |
| `/create-post` | createPost | PlaceholderPage | Create new post |

---

## 2. Guard Rules

### Authentication Guard

```
IF not authenticated
  AND not on /sign-in
THEN redirect to /sign-in
```

### Profile Completion Guard

```
IF authenticated
  AND profile.needsCompletion == true
  AND not on /complete-profile
THEN redirect to /complete-profile
```

### Onboarding Guard

```
IF authenticated
  AND profile is complete
  AND onboarding.isComplete == false
  AND not on /onboarding/*
THEN redirect to /onboarding/<current-step>
```

### Fully Authenticated Guard

```
IF authenticated
  AND profile is complete
  AND onboarding is complete
  AND on /sign-in OR /complete-profile OR /onboarding/*
THEN redirect to /
```

---

## 3. Loop Prevention

Guards check current location before redirecting:

```dart
// Example from guards.dart
if (!isAuthenticated) {
  if (!isOnSignInPage) {  // ← Check prevents loop
    return RoutePaths.signIn;
  }
  return null;  // Already on sign-in, no redirect
}
```

The `AuthNotifier` only fires `notifyListeners()` on meaningful state changes:
- User ID changes
- `needsCompletion` status changes
- Onboarding step changes
- Loading → Complete transitions

---

## 4. Navigation Methods

### Within Shell (Tab Navigation)

Use `context.go()` to switch tabs (replaces current route):

```dart
// Switch to discovery tab
context.go('/discovery');
```

### Outside Shell (Push New Screen)

Use `context.push()` to add to navigation stack:

```dart
// Open settings (can go back)
context.push('/settings');
```

### Replace Without Animation

Use `context.goNamed()` with route name:

```dart
context.goNamed('home');
```

### Go Back

```dart
if (context.canPop()) {
  context.pop();
}
```

---

## 5. Deep Linking Support

### URL Patterns

| Pattern | Example | Maps To |
|---------|---------|---------|
| `/user/:userId` | `/user/abc123` | UserProfilePage |
| `/chat/:chatId` | `/chat/xyz789` | ChatThreadPage |
| `/post/:postId` | `/post/post123` | PostDetailPage |
| `/stories/:userId` | `/stories/abc123` | StoryViewerPage |

### Building Dynamic Paths

```dart
// Use path helpers from RoutePaths
final path = RoutePaths.userProfilePath('abc123');  // '/user/abc123'
final chatPath = RoutePaths.chatThreadPath('xyz');   // '/chat/xyz'
```

---

## 6. ShellRoute Structure

```dart
ShellRoute(
  builder: (context, state, child) => BottomNavShellWrapper(
    location: state.uri.path,
    child: child,
  ),
  routes: [
    GoRoute(path: '/', ...),
    GoRoute(path: '/discovery', ...),
    GoRoute(path: '/matches', ...),
    GoRoute(path: '/notifications', ...),
    GoRoute(path: '/profile', ...),
  ],
)
```

The `BottomNavShell` widget:
1. Receives current `location` from state
2. Determines active tab based on path
3. Wraps child with `NavigationBar`
4. Handles tab selection with `context.go()`

---

## 7. Adding New Routes

### Step 1: Add Path Constant

```dart
// In route_paths.dart
static const String newFeature = '/new-feature';
static const String newFeatureDetail = '/new-feature/:id';

static String newFeatureDetailPath(String id) => '/new-feature/$id';
```

### Step 2: Create Page

```dart
// In features/new_feature/presentation/pages/new_feature_page.dart
class NewFeaturePage extends ConsumerWidget { ... }
```

### Step 3: Add Route

```dart
// In app_router.dart
GoRoute(
  path: RoutePaths.newFeature,
  name: 'newFeature',
  builder: (context, state) => const NewFeaturePage(),
),
```

### Step 4: Add to Shell (if tab)

If the route should be a bottom nav tab:
1. Add to `ShellRoute.routes`
2. Update `BottomNavShell._currentIndex` logic
3. Update `BottomNavShell._onTabSelected`
4. Add `NavigationDestination` to nav bar

---

## 8. Error Handling

### 404 Handler

```dart
errorBuilder: (context, state) => Scaffold(
  body: Center(
    child: Column(
      children: [
        Text('Página no encontrada'),
        Text('Ruta: ${state.uri.path}'),
        ElevatedButton(
          onPressed: () => context.go('/'),
          child: Text('Ir al inicio'),
        ),
      ],
    ),
  ),
),
```

---

## 9. Testing Routes

### Navigate and Verify

```dart
testWidgets('navigates to discovery', (tester) async {
  await tester.pumpWidget(ProviderScope(child: MyApp()));
  await tester.tap(find.byIcon(Icons.explore_outlined));
  await tester.pumpAndSettle();
  
  expect(find.byType(DiscoveryDeckPage), findsOneWidget);
});
```

### Mock Auth State for Guards

```dart
final container = ProviderContainer(
  overrides: [
    authStateProvider.overrideWith((ref) => AsyncValue.data(mockUser)),
  ],
);
```
