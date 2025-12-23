/// Onboarding step definitions.
/// Pure Dart - no Flutter dependencies.
library;

/// All possible onboarding steps in order.
enum OnboardingStep {
  /// Initial welcome screen
  start('start'),

  /// Profile photo upload
  photo('photo'),

  /// Additional details (bio, gender, etc.)
  details('details'),

  /// Interests selection
  interests('interests'),

  /// Location setup
  location('location'),

  /// Completion screen
  done('done');

  const OnboardingStep(this.value);

  /// String value stored in Firestore
  final String value;

  /// Get OnboardingStep from string value (with fallback to start)
  static OnboardingStep fromString(String? value) {
    if (value == null || value.isEmpty) return OnboardingStep.start;

    return OnboardingStep.values.firstWhere(
      (step) => step.value == value,
      orElse: () => OnboardingStep.start,
    );
  }

  /// Get the next step in the flow
  OnboardingStep? get next {
    final currentIndex = OnboardingStep.values.indexOf(this);
    if (currentIndex >= OnboardingStep.values.length - 1) return null;
    return OnboardingStep.values[currentIndex + 1];
  }

  /// Get the previous step in the flow
  OnboardingStep? get previous {
    final currentIndex = OnboardingStep.values.indexOf(this);
    if (currentIndex <= 0) return null;
    return OnboardingStep.values[currentIndex - 1];
  }

  /// Get step index (0-based)
  int get stepIndex => OnboardingStep.values.indexOf(this);

  /// Total number of steps
  static int get totalSteps => OnboardingStep.values.length;

  /// Check if this is the last step
  bool get isLast => this == OnboardingStep.done;

  /// Check if this is the first step
  bool get isFirst => this == OnboardingStep.start;

  /// Check if onboarding is complete (at done step or past it)
  bool get isComplete => this == OnboardingStep.done;
}

/// Maps onboarding steps to route paths.
class OnboardingRoutes {
  OnboardingRoutes._();

  /// Base path for onboarding routes
  static const String basePath = '/onboarding';

  /// Get route path for a step
  static String pathForStep(OnboardingStep step) {
    return '$basePath/${step.value}';
  }

  /// Get step from route path
  static OnboardingStep? stepFromPath(String path) {
    if (!path.startsWith(basePath)) return null;

    final stepValue = path.replaceFirst('$basePath/', '');
    return OnboardingStep.fromString(stepValue);
  }

  /// All onboarding route paths
  static List<String> get allPaths {
    return OnboardingStep.values.map((step) => pathForStep(step)).toList();
  }

  // Individual route constants
  static const String start = '$basePath/start';
  static const String photo = '$basePath/photo';
  static const String details = '$basePath/details';
  static const String interests = '$basePath/interests';
  static const String location = '$basePath/location';
  static const String done = '$basePath/done';
}
