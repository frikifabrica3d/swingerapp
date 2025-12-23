// =============================================================================
// DISCOVERY FIXTURES
// =============================================================================
// Mock data for discovery-related tests.
// =============================================================================

import 'package:swingerapp/features/discovery/domain/entities/discovery_profile.dart';

class DiscoveryFixtures {
  static const profile1 = DiscoveryProfile(
    uid: 'user1',
    displayName: 'User 1',
    age: 25,
    photoUrl: 'https://example.com/photo1.jpg',
    city: 'Madrid',
    bio: 'Bio 1',
    interests: ['travel', 'music'],
    additionalPhotos: ['https://example.com/photo1_2.jpg'],
  );

  static const profile2 = DiscoveryProfile(
    uid: 'user2',
    displayName: 'User 2',
    age: 28,
    photoUrl: 'https://example.com/photo2.jpg',
    city: 'Barcelona',
  );

  static const profile3 = DiscoveryProfile(
    uid: 'user3',
    displayName: 'User 3',
    age: 30,
    photoUrl: 'https://example.com/photo3.jpg',
  );

  static const candidatesResult = DiscoveryCandidatesResult(
    candidates: [profile1, profile2, profile3],
    hasMore: true,
    lastCursor: 'cursor123',
  );

  static const emptyResult = DiscoveryCandidatesResult(
    candidates: [],
    hasMore: false,
  );
}
