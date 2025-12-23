import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/onboarding_steps.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';
import '../widgets/interest_chip.dart';

/// Interests selection page in onboarding.
class OnboardingInterestsPage extends ConsumerStatefulWidget {
  const OnboardingInterestsPage({super.key});

  @override
  ConsumerState<OnboardingInterestsPage> createState() =>
      _OnboardingInterestsPageState();
}

class _OnboardingInterestsPageState
    extends ConsumerState<OnboardingInterestsPage> {
  final Set<String> _selectedInterests = {};

  static const int _minInterests = 3;
  static const int _maxInterests = 10;

  bool get _isValid => _selectedInterests.length >= _minInterests;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final uiState = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    final isLoading = uiState is OnboardingUiLoading;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.go(OnboardingRoutes.details),
        ),
        title: const Text('Tus intereses'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnboardingStepper(currentStep: OnboardingStep.interests),
              const SizedBox(height: 24),

              Text(
                '¿Qué te gusta hacer?',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Selecciona al menos $_minInterests intereses (máximo $_maxInterests)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),

              // Selection counter
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _isValid
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_selectedInterests.length}/$_maxInterests seleccionados',
                  style: TextStyle(
                    color: _isValid
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Interests grid
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: InterestsList.all.map((interest) {
                      final isSelected = _selectedInterests.contains(
                        interest.id,
                      );

                      return InterestChip(
                        label: interest.label,
                        icon: interest.icon,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedInterests.remove(interest.id);
                            } else if (_selectedInterests.length <
                                _maxInterests) {
                              _selectedInterests.add(interest.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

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

              // Validation hint
              if (!_isValid && _selectedInterests.isNotEmpty) ...[
                Center(
                  child: Text(
                    'Selecciona ${_minInterests - _selectedInterests.length} más',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              final success = await controller.skipStep(
                                OnboardingStep.interests,
                              );
                              if (success && context.mounted) {
                                context.go(OnboardingRoutes.location);
                              }
                            },
                      child: const Text('Omitir'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: !_isValid || isLoading
                          ? null
                          : () async {
                              final success = await controller.saveInterests(
                                _selectedInterests.toList(),
                              );
                              if (success && context.mounted) {
                                context.go(OnboardingRoutes.location);
                              }
                            },
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continuar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
