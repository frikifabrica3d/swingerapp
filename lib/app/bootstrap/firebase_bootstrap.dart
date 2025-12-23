import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'emulator_config.dart';

/// Result of Firebase initialization.
sealed class FirebaseInitResult {
  const FirebaseInitResult();
}

/// Firebase initialized successfully.
class FirebaseInitSuccess extends FirebaseInitResult {
  const FirebaseInitSuccess();
}

/// Firebase initialization failed.
class FirebaseInitFailure extends FirebaseInitResult {
  const FirebaseInitFailure(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;

  String get message {
    if (error is FirebaseException) {
      return (error as FirebaseException).message ?? error.toString();
    }
    return error.toString();
  }
}

/// Handles Firebase initialization with error handling.
/// Includes App Check activation for production security.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isInitialized = false;

  /// Whether Firebase has been successfully initialized.
  static bool get isInitialized => _isInitialized;

  /// Initializes Firebase with proper error handling.
  ///
  /// Returns [FirebaseInitSuccess] if initialization succeeds,
  /// or [FirebaseInitFailure] with error details if it fails.
  ///
  /// App Check is activated automatically:
  /// - Debug: Uses debug provider (no attestation)
  /// - Release: Uses Play Integrity (Android) / App Attest (iOS)
  static Future<FirebaseInitResult> initialize() async {
    // If already initialized, return success
    if (_isInitialized) {
      return const FirebaseInitSuccess();
    }

    try {
      // Step 1: Initialize Firebase Core
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Step 1.5: Connect to emulators if enabled (explicitly via USE_EMULATORS flag)
      if (const bool.fromEnvironment('USE_EMULATORS', defaultValue: false)) {
        await _connectToEmulatorsIfEnabled();
      }

      // Step 2: Activate App Check
      // This protects Firestore, Storage, and other Firebase services
      // from unauthorized access by non-app clients.
      await _activateAppCheck();

      _isInitialized = true;

      if (kDebugMode) {
        print('✅ Firebase initialized successfully');
        print('✅ App Check activated');
      }

      return const FirebaseInitSuccess();
    } catch (error, stackTrace) {
      if (kDebugMode) {
        print('❌ Firebase initialization failed: $error');
        print(stackTrace);
      }

      return FirebaseInitFailure(error, stackTrace);
    }
  }

  /// Activates Firebase App Check with appropriate providers.
  ///
  /// - **Debug mode**: Uses debug provider for local testing
  /// - **Release mode**: Uses Play Integrity (Android) / App Attest (iOS)
  ///
  /// IMPORTANT: For App Check to work in production, you must:
  /// 1. Register your app's SHA-256 certificate in Firebase Console
  /// 2. Enable Play Integrity API in Google Cloud Console
  /// 3. Enable enforcement in Firebase Console > App Check
  static Future<void> _activateAppCheck() async {
    try {
      await FirebaseAppCheck.instance.activate(
        androidProvider: kDebugMode
            ? AndroidProvider
                  .debug // En emulador requiere registrar el debug token
            : AndroidProvider.playIntegrity,
        appleProvider: kDebugMode
            ? AppleProvider.debug
            : AppleProvider.appAttest,
      );

      if (kDebugMode) {
        print('🛡️ App Check provider: ${kDebugMode ? "Debug" : "Production"}');
      }
    } catch (e) {
      // App Check activation failure should not block the app
      // but should be logged for monitoring
      if (kDebugMode) {
        print('⚠️ App Check activation failed: $e');
        print('   This may cause issues with Firestore/Storage in production');
      }

      // In production, you might want to report this to crashlytics
      // and handle it appropriately (e.g., limited functionality)
    }
  }

  /// Connects to Firebase Emulators if enabled
  /// Only runs in development builds with USE_EMULATORS flag
  static Future<void> _connectToEmulatorsIfEnabled() async {
    try {
      await EmulatorConfig.connectToEmulators();
    } catch (e) {
      // Emulator connection is optional, don't fail initialization
      if (kDebugMode) {
        print('⚠️  Could not connect to emulators: $e');
        print('   Continuing with production Firebase');
      }
    }
  }

  /// Resets the initialization state (useful for testing or retry).
  static void reset() {
    _isInitialized = false;
  }
}
