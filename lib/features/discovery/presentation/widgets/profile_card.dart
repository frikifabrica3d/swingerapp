// =============================================================================
// PROFILE CARD WIDGET
// =============================================================================
// Card widget for displaying a discovery profile.
// Used in the swipe deck.
// =============================================================================

import 'package:flutter/material.dart';

import '../../domain/entities/discovery_profile.dart';

/// Card displaying a discovery profile.
class ProfileCard extends StatefulWidget {
  const ProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.showDetails = true,
    this.isTopCard = true,
  });

  final DiscoveryProfile profile;
  final VoidCallback? onTap;
  final bool showDetails;
  final bool isTopCard;

  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  int _currentPhotoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = widget.profile;
    final photos = profile.allPhotos;

    return GestureDetector(
      onTap: widget.onTap,
      onTapUp: (details) {
        // Tap left/right to navigate photos
        final screenWidth = MediaQuery.of(context).size.width;
        final tapX = details.localPosition.dx;

        if (photos.length > 1) {
          setState(() {
            if (tapX < screenWidth / 3) {
              // Tap left - previous photo
              _currentPhotoIndex = (_currentPhotoIndex - 1).clamp(
                0,
                photos.length - 1,
              );
            } else if (tapX > screenWidth * 2 / 3) {
              // Tap right - next photo
              _currentPhotoIndex = (_currentPhotoIndex + 1).clamp(
                0,
                photos.length - 1,
              );
            }
          });
        }
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: widget.isTopCard
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            _buildPhoto(photos, theme),

            // Gradient overlay
            _buildGradientOverlay(),

            // Photo indicators
            if (photos.length > 1) _buildPhotoIndicators(photos.length),

            // Profile info
            if (widget.showDetails) _buildProfileInfo(profile, theme),

            // Online indicator
            if (profile.isRecentlyActive) _buildOnlineIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto(List<String> photos, ThemeData theme) {
    if (photos.isEmpty) {
      return Container(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.person,
          size: 80,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final photoUrl = photos[_currentPhotoIndex.clamp(0, photos.length - 1)];

    return Image.network(
      photoUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.broken_image,
            size: 80,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: 0.3),
            Colors.black.withValues(alpha: 0.8),
          ],
          stops: const [0.0, 0.4, 0.7, 1.0],
        ),
      ),
    );
  }

  Widget _buildPhotoIndicators(int count) {
    return Positioned(
      top: 12,
      left: 16,
      right: 16,
      child: Row(
        children: List.generate(count, (index) {
          return Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: index == _currentPhotoIndex
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProfileInfo(DiscoveryProfile profile, ThemeData theme) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Name and age
          Row(
            children: [
              Expanded(
                child: Text(
                  '${profile.displayName}, ${profile.age}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (profile.isRecentlyActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Online',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),

          // Location and distance
          if (profile.city != null || profile.hasDistance)
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  [
                    if (profile.city != null) profile.city,
                    if (profile.distanceText != null) profile.distanceText,
                  ].join(' • '),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),

          // Bio preview
          if (profile.hasBio) ...[
            const SizedBox(height: 8),
            Text(
              profile.bio!,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          // Interests
          if (profile.hasInterests) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: profile.interests.take(3).map((interest) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    interest,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOnlineIndicator() {
    return Positioned(
      top: 20,
      right: 16,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}
