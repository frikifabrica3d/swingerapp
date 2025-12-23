// =============================================================================
// SWIPE FEEDBACK OVERLAY
// =============================================================================
// Visual feedback overlay shown after a swipe action.
// =============================================================================

import 'package:flutter/material.dart';

import '../../domain/entities/swipe.dart';

/// Animated overlay showing swipe feedback (LIKE/NOPE/SUPERLIKE).
class SwipeFeedbackOverlay extends StatefulWidget {
  const SwipeFeedbackOverlay({
    super.key,
    required this.direction,
    required this.onComplete,
    this.duration = const Duration(milliseconds: 600),
  });

  final SwipeDirection direction;
  final VoidCallback onComplete;
  final Duration duration;

  @override
  State<SwipeFeedbackOverlay> createState() => _SwipeFeedbackOverlayState();
}

class _SwipeFeedbackOverlayState extends State<SwipeFeedbackOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.5,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
    ]).animate(_controller);

    _fadeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_controller);

    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: _buildFeedbackContent(config),
          ),
        );
      },
    );
  }

  Widget _buildFeedbackContent(_FeedbackConfig config) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: config.color, width: 3),
        boxShadow: [
          BoxShadow(
            color: config.color.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, color: config.color, size: 48),
          const SizedBox(width: 12),
          Text(
            config.text,
            style: TextStyle(
              color: config.color,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  _FeedbackConfig _getConfig() {
    switch (widget.direction) {
      case SwipeDirection.like:
        return _FeedbackConfig(
          text: 'LIKE',
          icon: Icons.favorite,
          color: Colors.green,
          backgroundColor: Colors.green.withValues(alpha: 0.1),
        );
      case SwipeDirection.nope:
        return _FeedbackConfig(
          text: 'NOPE',
          icon: Icons.close,
          color: Colors.red,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
        );
      case SwipeDirection.superlike:
        return _FeedbackConfig(
          text: 'SUPER',
          icon: Icons.star,
          color: Colors.blue,
          backgroundColor: Colors.blue.withValues(alpha: 0.1),
        );
    }
  }
}

class _FeedbackConfig {
  const _FeedbackConfig({
    required this.text,
    required this.icon,
    required this.color,
    required this.backgroundColor,
  });

  final String text;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
}

/// Match celebration overlay
class MatchCelebrationOverlay extends StatefulWidget {
  const MatchCelebrationOverlay({
    super.key,
    required this.profileName,
    required this.profilePhotoUrl,
    required this.onMessage,
    required this.onContinue,
  });

  final String profileName;
  final String profilePhotoUrl;
  final VoidCallback onMessage;
  final VoidCallback onContinue;

  @override
  State<MatchCelebrationOverlay> createState() =>
      _MatchCelebrationOverlayState();
}

class _MatchCelebrationOverlayState extends State<MatchCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.black54,
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Hearts animation
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite, color: Colors.pink, size: 40),
                    const SizedBox(width: 8),
                    Icon(Icons.favorite, color: Colors.red, size: 48),
                    const SizedBox(width: 8),
                    Icon(Icons.favorite, color: Colors.pink, size: 40),
                  ],
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  '¡Es un Match!',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Tú y ${widget.profileName} se han gustado mutuamente.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),

                // Profile photo
                CircleAvatar(
                  radius: 50,
                  backgroundImage: widget.profilePhotoUrl.isNotEmpty
                      ? NetworkImage(widget.profilePhotoUrl)
                      : null,
                  child: widget.profilePhotoUrl.isEmpty
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: widget.onContinue,
                      child: const Text('Seguir explorando'),
                    ),
                    const SizedBox(width: 16),
                    FilledButton.icon(
                      onPressed: widget.onMessage,
                      icon: const Icon(Icons.message),
                      label: const Text('Enviar mensaje'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
