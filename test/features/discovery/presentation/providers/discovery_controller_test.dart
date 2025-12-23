// =============================================================================
// DISCOVERY CONTROLLER TEST
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:swingerapp/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:swingerapp/features/discovery/presentation/providers/discovery_controller.dart';
import 'package:swingerapp/features/swipes/domain/repositories/swipes_repository.dart';
import 'package:swingerapp/features/swipes/domain/entities/swipe.dart';

import '../../../../fixtures/discovery_fixtures.dart';

class MockDiscoveryRepository extends Mock implements DiscoveryRepository {}

class MockSwipesRepository extends Mock implements SwipesRepository {}

void main() {
  late DiscoveryController controller;
  late MockDiscoveryRepository mockDiscoveryRepository;
  late MockSwipesRepository mockSwipesRepository;

  const userId = 'user_123';
  final now = DateTime.now();

  setUpAll(() {
    registerFallbackValue(SwipeDirection.like);
  });

  setUp(() {
    mockDiscoveryRepository = MockDiscoveryRepository();
    mockSwipesRepository = MockSwipesRepository();
    controller = DiscoveryController(
      discoveryRepository: mockDiscoveryRepository,
      swipesRepository: mockSwipesRepository,
    );

    when(
      () => mockSwipesRepository.getSwipeLimits(userId: any(named: 'userId')),
    ).thenAnswer((_) async => SwipeLimits.free());
  });

  group('DiscoveryController', () {
    test('initialize loads candidates successfully', () async {
      // Arrange
      when(
        () => mockDiscoveryRepository.getCandidates(currentUserId: userId),
      ).thenAnswer(
        (_) async => DiscoverySuccess(DiscoveryFixtures.candidatesResult),
      );

      // Act
      await controller.initialize(userId);

      // Assert
      expect(controller.state, isA<DiscoveryLoaded>());
      final loadedState = controller.state as DiscoveryLoaded;
      expect(loadedState.candidates, hasLength(3));
      expect(loadedState.candidates.first, DiscoveryFixtures.profile1);
    });

    test('initialize handles empty state', () async {
      // Arrange
      when(
        () => mockDiscoveryRepository.getCandidates(currentUserId: userId),
      ).thenAnswer(
        (_) async => DiscoverySuccess(DiscoveryFixtures.emptyResult),
      );

      // Act
      await controller.initialize(userId);

      // Assert
      expect(controller.state, isA<DiscoveryEmpty>());
    });

    test('initialize handles error', () async {
      // Arrange
      when(
        () => mockDiscoveryRepository.getCandidates(currentUserId: userId),
      ).thenAnswer(
        (_) async => const DiscoveryError('Network error', code: 'network'),
      );

      // Act
      await controller.initialize(userId);

      // Assert
      expect(controller.state, isA<DiscoveryErrorState>());
      expect(
        (controller.state as DiscoveryErrorState).message,
        'Network error',
      );
    });

    test('swipe moves to next candidate', () async {
      // Arrange (Initialize first)
      when(
        () => mockDiscoveryRepository.getCandidates(currentUserId: userId),
      ).thenAnswer(
        (_) async => DiscoverySuccess(DiscoveryFixtures.candidatesResult),
      );

      when(
        () => mockSwipesRepository.sendSwipe(
          fromUid: userId,
          toUid: any(named: 'toUid'),
          direction: any(named: 'direction'),
        ),
      ).thenAnswer(
        (_) async => SwipeSuccess(
          swipe: Swipe(
            fromUid: userId,
            toUid: 'target',
            direction: SwipeDirection.like,
            createdAt: now,
          ),
          isMatch: false,
        ),
      );

      await controller.initialize(userId);
      final initialIndex = (controller.state as DiscoveryLoaded).currentIndex;

      // Act
      await controller.swipe(SwipeDirection.like);

      // Assert
      expect(controller.state, isA<DiscoveryLoaded>());
      expect(
        (controller.state as DiscoveryLoaded).currentIndex,
        initialIndex + 1,
      );
      expect((controller.state as DiscoveryLoaded).canUndo, true);

      // Verify that sendSwipe was called
      verify(
        () => mockSwipesRepository.sendSwipe(
          fromUid: userId,
          toUid: DiscoveryFixtures.profile1.uid,
          direction: SwipeDirection.like,
        ),
      ).called(1);
    });

    test('undo restores previous candidate', () async {
      // Arrange (Initialize and Swipe first)
      when(
        () => mockDiscoveryRepository.getCandidates(currentUserId: userId),
      ).thenAnswer(
        (_) async => DiscoverySuccess(DiscoveryFixtures.candidatesResult),
      );

      when(
        () => mockSwipesRepository.sendSwipe(
          fromUid: userId,
          toUid: any(named: 'toUid'),
          direction: any(named: 'direction'),
        ),
      ).thenAnswer(
        (_) async => SwipeSuccess(
          swipe: Swipe(
            fromUid: userId,
            toUid: 'user1',
            direction: SwipeDirection.like,
            createdAt: now,
          ),
          isMatch: false,
        ),
      );

      when(
        () => mockSwipesRepository.undoSwipe(
          fromUid: userId,
          toUid: any(named: 'toUid'),
        ),
      ).thenAnswer(
        (_) async => SwipeSuccess(
          swipe: Swipe(
            fromUid: userId,
            toUid: 'user1',
            direction: SwipeDirection.like,
            createdAt: now,
          ),
        ),
      );

      await controller.initialize(userId);
      await controller.swipe(SwipeDirection.like);
      final indexAfterSwipe =
          (controller.state as DiscoveryLoaded).currentIndex;

      // Act
      await controller.undo();

      // Assert
      expect(controller.state, isA<DiscoveryLoaded>());
      expect(
        (controller.state as DiscoveryLoaded).currentIndex,
        indexAfterSwipe - 1,
      );
      expect((controller.state as DiscoveryLoaded).canUndo, false);

      verify(
        () => mockSwipesRepository.undoSwipe(
          fromUid: userId,
          toUid: DiscoveryFixtures.profile1.uid,
        ),
      ).called(1);
    });
  });
}
