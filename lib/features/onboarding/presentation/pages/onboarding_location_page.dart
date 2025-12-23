import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/onboarding_steps.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';

/// Location setup page in onboarding.
class OnboardingLocationPage extends ConsumerStatefulWidget {
  const OnboardingLocationPage({super.key});

  @override
  ConsumerState<OnboardingLocationPage> createState() =>
      _OnboardingLocationPageState();
}

class _OnboardingLocationPageState
    extends ConsumerState<OnboardingLocationPage> {
  final _cityController = TextEditingController();
  String? _selectedCountry;

  // Popular countries list
  static const _countries = [
    ('ES', 'España', '🇪🇸'),
    ('MX', 'México', '🇲🇽'),
    ('AR', 'Argentina', '🇦🇷'),
    ('CO', 'Colombia', '🇨🇴'),
    ('CL', 'Chile', '🇨🇱'),
    ('PE', 'Perú', '🇵🇪'),
    ('VE', 'Venezuela', '🇻🇪'),
    ('US', 'Estados Unidos', '🇺🇸'),
    ('OTHER', 'Otro', '🌍'),
  ];

  bool get _isValid =>
      _cityController.text.length >= 2 && _selectedCountry != null;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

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
          onPressed: () => context.go(OnboardingRoutes.interests),
        ),
        title: const Text('Tu ubicación'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OnboardingStepper(currentStep: OnboardingStep.location),
              const SizedBox(height: 32),

              // Location icon
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on,
                    size: 60,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                '¿Dónde te encuentras?',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Esto nos ayuda a mostrarte personas cerca de ti.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Country selector
              Text(
                'País',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _countries.map((country) {
                  final (code, name, flag) = country;
                  final isSelected = _selectedCountry == code;

                  return ChoiceChip(
                    label: Text('$flag $name'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCountry = selected ? code : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // City input
              Text(
                'Ciudad',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                decoration: InputDecoration(
                  hintText: 'Ej: Madrid, Barcelona...',
                  prefixIcon: const Icon(Icons.location_city),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 32),

              // Privacy note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.privacy_tip,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tu ubicación exacta nunca se comparte. Solo mostramos una distancia aproximada.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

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

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              final success = await controller.skipStep(
                                OnboardingStep.location,
                              );
                              if (success && context.mounted) {
                                context.go(OnboardingRoutes.done);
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
                              final countryName = _countries
                                  .firstWhere((c) => c.$1 == _selectedCountry)
                                  .$2;

                              final success = await controller.saveLocation(
                                city: _cityController.text,
                                country: countryName,
                              );
                              if (success && context.mounted) {
                                context.go(OnboardingRoutes.done);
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
