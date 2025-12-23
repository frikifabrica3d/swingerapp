import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/onboarding_steps.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';

/// Details page (bio, gender) in onboarding.
class OnboardingDetailsPage extends ConsumerStatefulWidget {
  const OnboardingDetailsPage({super.key});

  @override
  ConsumerState<OnboardingDetailsPage> createState() =>
      _OnboardingDetailsPageState();
}

class _OnboardingDetailsPageState extends ConsumerState<OnboardingDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  String? _selectedGender;

  static const _genderOptions = [
    ('male', 'Hombre', Icons.male),
    ('female', 'Mujer', Icons.female),
    ('non_binary', 'No binario', Icons.transgender),
    ('other', 'Otro', Icons.person),
    ('prefer_not_to_say', 'Prefiero no decir', Icons.visibility_off),
  ];

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  bool get _isValid {
    return _bioController.text.length >= 10 &&
        _bioController.text.length <= 200 &&
        _selectedGender != null;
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
          onPressed: () => context.go(OnboardingRoutes.photo),
        ),
        title: const Text('Cuéntanos sobre ti'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const OnboardingStepper(currentStep: OnboardingStep.details),
                const SizedBox(height: 32),

                // Bio section
                Text(
                  'Bio',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Escribe algo sobre ti (mínimo 10 caracteres)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bioController,
                  maxLines: 4,
                  maxLength: 200,
                  decoration: InputDecoration(
                    hintText: 'Me encanta viajar, conocer gente nueva...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    if (value == null || value.length < 10) {
                      return 'Mínimo 10 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Gender section
                Text(
                  'Identidad de género',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _genderOptions.map((option) {
                    final (id, label, icon) = option;
                    final isSelected = _selectedGender == id;

                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 18),
                          const SizedBox(width: 6),
                          Text(label),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedGender = selected ? id : null;
                        });
                      },
                    );
                  }).toList(),
                ),
                if (_selectedGender == null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Selecciona una opción',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 32),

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
                            style: TextStyle(
                              color: colorScheme.onErrorContainer,
                            ),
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
                                  OnboardingStep.details,
                                );
                                if (success && context.mounted) {
                                  context.go(OnboardingRoutes.interests);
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
                                if (_formKey.currentState!.validate()) {
                                  final success = await controller.saveDetails(
                                    bio: _bioController.text,
                                    gender: _selectedGender!,
                                  );
                                  if (success && context.mounted) {
                                    context.go(OnboardingRoutes.interests);
                                  }
                                }
                              },
                        child: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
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
      ),
    );
  }
}
