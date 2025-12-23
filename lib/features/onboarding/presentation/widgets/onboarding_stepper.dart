import 'package:flutter/material.dart';

import '../../../../core/constants/onboarding_steps.dart';

/// Visual stepper showing current progress in onboarding.
class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({
    super.key,
    required this.currentStep,
    this.showLabels = false,
  });

  final OnboardingStep currentStep;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Exclude 'done' from visual steps (it's the completion screen)
    final steps = OnboardingStep.values
        .where((s) => s != OnboardingStep.done)
        .toList();
    final currentIndex = steps.indexOf(currentStep);
    final adjustedIndex = currentIndex < 0 ? steps.length : currentIndex;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: List.generate(steps.length * 2 - 1, (index) {
              if (index.isOdd) {
                // Connector line
                final stepIndex = index ~/ 2;
                final isCompleted = stepIndex < adjustedIndex;
                return Expanded(
                  child: Container(
                    height: 3,
                    color: isCompleted
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest,
                  ),
                );
              } else {
                // Step circle
                final stepIndex = index ~/ 2;
                final step = steps[stepIndex];
                final isCompleted = stepIndex < adjustedIndex;
                final isCurrent = stepIndex == adjustedIndex;

                return _StepCircle(
                  step: step,
                  isCompleted: isCompleted,
                  isCurrent: isCurrent,
                  showLabel: showLabels,
                );
              }
            }),
          ),
        ),
        if (showLabels) ...[
          const SizedBox(height: 8),
          // Step labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: steps.map((step) {
                final stepIndex = steps.indexOf(step);
                final isCompleted = stepIndex < adjustedIndex;
                final isCurrent = stepIndex == adjustedIndex;

                return Text(
                  _stepLabel(step),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isCurrent
                        ? colorScheme.primary
                        : isCompleted
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  String _stepLabel(OnboardingStep step) {
    switch (step) {
      case OnboardingStep.start:
        return 'Start';
      case OnboardingStep.photo:
        return 'Photo';
      case OnboardingStep.details:
        return 'Details';
      case OnboardingStep.interests:
        return 'Interests';
      case OnboardingStep.location:
        return 'Location';
      case OnboardingStep.done:
        return 'Done';
    }
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.step,
    required this.isCompleted,
    required this.isCurrent,
    required this.showLabel,
  });

  final OnboardingStep step;
  final bool isCompleted;
  final bool isCurrent;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final size = isCurrent ? 32.0 : 24.0;
    final color = isCompleted || isCurrent
        ? colorScheme.primary
        : colorScheme.surfaceContainerHighest;
    final iconColor = isCompleted || isCurrent
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted
            ? Icon(Icons.check, size: 16, color: iconColor)
            : Text(
                '${step.stepIndex + 1}',
                style: TextStyle(
                  color: iconColor,
                  fontSize: isCurrent ? 14 : 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
