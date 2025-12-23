import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_paths.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state_provider.dart';

/// Completion page of onboarding.
class OnboardingDonePage extends ConsumerWidget {
  const OnboardingDonePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final uiState = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final progress = ref.watch(onboardingProgressProvider).valueOrNull;

    final isLoading = uiState is OnboardingUiLoading;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Success animation/icon
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withOpacity(0.3),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.celebration,
                    size: 80,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              Text(
                '¡Todo listo!',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tu perfil está configurado y listo para empezar a conectar.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // Summary card
              if (progress != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        icon: Icons.photo_camera,
                        label: 'Foto de perfil',
                        isComplete: progress.hasPhoto,
                      ),
                      const SizedBox(height: 12),
                      _SummaryRow(
                        icon: Icons.person,
                        label: 'Bio y detalles',
                        isComplete: progress.hasDetails,
                      ),
                      const SizedBox(height: 12),
                      _SummaryRow(
                        icon: Icons.interests,
                        label: 'Intereses',
                        isComplete: progress.hasInterests,
                        detail: progress.hasInterests
                            ? '${progress.interests.length} seleccionados'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      _SummaryRow(
                        icon: Icons.location_on,
                        label: 'Ubicación',
                        isComplete: progress.hasLocation,
                        detail: progress.city,
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(),

              // Error message
              if (uiState is OnboardingUiError) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          uiState.message,
                          style: TextStyle(color: colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Complete button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final success = await controller.finishOnboarding();
                          if (success && context.mounted) {
                            context.go(RoutePaths.home);
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Empezar a explorar',
                              style: TextStyle(fontSize: 18),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.isComplete,
    this.detail,
  });

  final IconData icon;
  final String label;
  final bool isComplete;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isComplete
                ? colorScheme.primaryContainer
                : colorScheme.surface,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: isComplete
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
              if (detail != null)
                Text(
                  detail!,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        Icon(
          isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isComplete ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ],
    );
  }
}
