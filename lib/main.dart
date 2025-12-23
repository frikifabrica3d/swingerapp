import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'app/app.dart';
import 'app/bootstrap/firebase_bootstrap.dart';
import 'app/bootstrap/app_startup.dart';
import 'core/widgets/loading_state.dart';
import 'core/widgets/error_state.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();
}

/// Application entry point.
/// Initializes Firebase and wraps the app with ProviderScope.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const ProviderScope(child: AppBootstrapWrapper()));
}

/// Wrapper widget that handles app initialization.
/// Shows loading state while initializing, error state on failure.
class AppBootstrapWrapper extends StatefulWidget {
  const AppBootstrapWrapper({super.key});

  @override
  State<AppBootstrapWrapper> createState() => _AppBootstrapWrapperState();
}

class _AppBootstrapWrapperState extends State<AppBootstrapWrapper> {
  /// Current initialization state
  late Future<FirebaseInitResult> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initialize();
  }

  /// Performs all initialization tasks.
  Future<FirebaseInitResult> _initialize() async {
    // Initialize Firebase first
    final firebaseResult = await FirebaseBootstrap.initialize();

    // If Firebase failed, don't continue
    if (firebaseResult is FirebaseInitFailure) {
      return firebaseResult;
    }

    // Run other startup tasks
    await AppStartup.run();

    // Initialize Push Notifications
    await _initPushNotifications();

    return firebaseResult;
  }

  Future<void> _initPushNotifications() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Request permission
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      // Foreground presentation options for iOS
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      debugPrint('Error initializing push notifications: $e');
    }
  }

  /// Retries initialization after a failure.
  void _retry() {
    setState(() {
      FirebaseBootstrap.reset();
      _initFuture = _initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseInitResult>(
      future: _initFuture,
      builder: (context, snapshot) {
        // While loading, show loading screen
        if (snapshot.connectionState != ConnectionState.done) {
          return const _BootstrapLoadingScreen();
        }

        // Check for errors
        final result = snapshot.data;

        if (result is FirebaseInitFailure) {
          return _BootstrapErrorScreen(
            message: result.message,
            onRetry: _retry,
          );
        }

        // Success - show the actual app
        return const MyApp();
      },
    );
  }
}

/// Loading screen shown during app initialization.
class _BootstrapLoadingScreen extends StatelessWidget {
  const _BootstrapLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Scaffold(body: LoadingState(message: 'Starting up...')),
    );
  }
}

/// Error screen shown when initialization fails.
class _BootstrapErrorScreen extends StatelessWidget {
  const _BootstrapErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: ErrorState(
          message: message,
          onRetry: onRetry,
          retryLabel: 'Retry',
        ),
      ),
    );
  }
}
