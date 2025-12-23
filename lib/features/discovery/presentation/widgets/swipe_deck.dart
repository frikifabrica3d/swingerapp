// =============================================================================
// SWIPE DECK WIDGET
// =============================================================================
// Draggable card stack widget for Tinder-style swiping.
// =============================================================================

import 'package:flutter/material.dart';

import '../../domain/entities/discovery_profile.dart';
import '../../../swipes/domain/entities/swipe.dart';
import 'profile_card.dart';

/// Swipeable card deck widget.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.profiles,
    required this.currentIndex,
    required this.onSwipe,
    this.onCardTap,
  });

  final List<DiscoveryProfile> profiles;
  final int currentIndex;
  final void Function(SwipeDirection direction) onSwipe;
  final void Function(DiscoveryProfile profile)? onCardTap;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Offset _cardOffset = Offset.zero;
  double _cardAngle = 0;

  // Thresholds for swipe detection
  static const double _swipeThreshold = 100;
  static const double _swipeVelocityThreshold = 300;
  static const double _maxAngle = 0.3; // radians

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset card position when index changes (after swipe)
    if (widget.currentIndex != oldWidget.currentIndex) {
      _resetCard();
    }
  }

  void _resetCard() {
    setState(() {
      _cardOffset = Offset.zero;
      _cardAngle = 0;
    });
  }

  void _onPanStart(DragStartDetails details) {
    _animationController.stop();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _cardOffset += details.delta;
      // Calculate angle based on horizontal position
      _cardAngle = (_cardOffset.dx / 300).clamp(-_maxAngle, _maxAngle);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;

    // Check for swipe
    if (_cardOffset.dx.abs() > _swipeThreshold ||
        velocity.dx.abs() > _swipeVelocityThreshold) {
      // Determine direction
      final direction = _cardOffset.dx > 0
          ? SwipeDirection.like
          : SwipeDirection.nope;

      _animateSwipeOut(direction);
    } else {
      // Return to center
      _animateToCenter();
    }
  }

  void _animateSwipeOut(SwipeDirection direction) {
    final screenWidth = MediaQuery.of(context).size.width;
    final targetX = direction == SwipeDirection.like
        ? screenWidth * 1.5
        : -screenWidth * 1.5;
    final targetY = _cardOffset.dy;

    final offsetAnimation =
        Tween<Offset>(
          begin: _cardOffset,
          end: Offset(targetX, targetY),
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    offsetAnimation.addListener(() {
      setState(() {
        _cardOffset = offsetAnimation.value;
      });
    });

    _animationController.forward(from: 0).then((_) {
      widget.onSwipe(direction);
      _resetCard();
    });
  }

  void _animateToCenter() {
    final offsetAnimation = Tween<Offset>(begin: _cardOffset, end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    final angleAnimation = Tween<double>(begin: _cardAngle, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    offsetAnimation.addListener(() {
      setState(() {
        _cardOffset = offsetAnimation.value;
        _cardAngle = angleAnimation.value;
      });
    });

    _animationController.forward(from: 0);
  }

  /// Programmatically swipe the card
  void swipe(SwipeDirection direction) {
    _animateSwipeOut(direction);
  }

  @override
  Widget build(BuildContext context) {
    // Get current and next profiles
    final hasCurrentProfile = widget.currentIndex < widget.profiles.length;
    final hasNextProfile = widget.currentIndex + 1 < widget.profiles.length;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Background card (next profile)
        if (hasNextProfile)
          Positioned.fill(
            child: Transform.scale(
              scale: 0.95,
              child: ProfileCard(
                profile: widget.profiles[widget.currentIndex + 1],
                isTopCard: false,
                showDetails: true,
              ),
            ),
          ),

        // Top card (current profile)
        if (hasCurrentProfile)
          Positioned.fill(
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.translationValues(
                  _cardOffset.dx,
                  _cardOffset.dy,
                  0,
                )..rotateZ(_cardAngle),
                child: Stack(
                  children: [
                    ProfileCard(
                      profile: widget.profiles[widget.currentIndex],
                      isTopCard: true,
                      showDetails: true,
                      onTap: widget.onCardTap != null
                          ? () => widget.onCardTap!(
                              widget.profiles[widget.currentIndex],
                            )
                          : null,
                    ),

                    // Like/Nope overlays
                    _buildSwipeOverlay(),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSwipeOverlay() {
    final swipeProgress = (_cardOffset.dx / _swipeThreshold).clamp(-1.0, 1.0);

    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Like overlay (right swipe)
            if (swipeProgress > 0)
              Positioned(
                top: 40,
                left: 20,
                child: Opacity(
                  opacity: swipeProgress,
                  child: Transform.rotate(
                    angle: -0.3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green, width: 3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'LIKE',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Nope overlay (left swipe)
            if (swipeProgress < 0)
              Positioned(
                top: 40,
                right: 20,
                child: Opacity(
                  opacity: swipeProgress.abs(),
                  child: Transform.rotate(
                    angle: 0.3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red, width: 3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'NOPE',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
