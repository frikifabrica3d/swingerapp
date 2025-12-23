import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Configuration for Firebase Emulators
/// Allows running app against local Firebase services during development
class EmulatorConfig {
  /// Whether to use emulators (controlled via --dart-define)
  /// Default: FALSE to use production Firebase Cloud
  /// Set to true only when running emulators explicitly
  static const bool useEmulators = bool.fromEnvironment(
    'USE_EMULATORS',
    defaultValue: false, // Changed from kDebugMode to false
  );

  /// Emulator host (localhost or 10.0.2.2 for Android emulator)
  static const String host = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: 'localhost',
  );

  /// Connect all Firebase services to local emulators
  ///
  /// Call this AFTER Firebase.initializeApp() and BEFORE any Firebase usage
  ///
  /// Example:
  /// ```dart
  /// await Firebase.initializeApp();
  /// await EmulatorConfig.connectToEmulators();
  /// ```
  static Future<void> connectToEmulators() async {
    if (!useEmulators) {
      if (kDebugMode) {
        print('🌐 Using PRODUCTION Firebase services');
      }
      return;
    }

    try {
      // Firestore
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
      if (kDebugMode) {
        print('🔥 Firestore Emulator: $host:8080');
      }

      // Auth
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
      if (kDebugMode) {
        print('🔐 Auth Emulator: $host:9099');
      }

      // Storage
      await FirebaseStorage.instance.useStorageEmulator(host, 9199);
      if (kDebugMode) {
        print('📦 Storage Emulator: $host:9199');
      }

      if (kDebugMode) {
        print('✅ All emulators connected');
        print('   UI: http://localhost:4000');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to connect to emulators: $e');
        print('   Make sure emulators are running: firebase emulators:start');
      }
      rethrow;
    }
  }

  /// Check if emulators are enabled
  static bool get isEnabled => useEmulators;

  /// Get emulator host for current platform
  /// - Android Emulator: 10.0.2.2
  /// - iOS Simulator / Real Device / Web: localhost
  static String getHost() {
    // You could add platform detection here if needed
    // For now, using the environment variable or default
    return host;
  }
}
