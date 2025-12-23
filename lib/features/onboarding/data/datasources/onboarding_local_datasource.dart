// Local datasource stub for onboarding.
// Currently not used - could be implemented for offline caching if needed.

/// Local data source for caching onboarding progress.
/// Currently a stub - implement SharedPreferences or similar if needed.
class OnboardingLocalDatasource {
  // TODO: Implement local caching if needed for offline support

  /// Get cached onboarding step.
  Future<String?> getCachedStep() async {
    return null; // No local cache implemented yet
  }

  /// Cache current onboarding step.
  Future<void> cacheStep(String step) async {
    // No-op for now
  }

  /// Clear cached data.
  Future<void> clearCache() async {
    // No-op for now
  }
}
