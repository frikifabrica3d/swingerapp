import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../providers/profile_controller.dart';

/// Page for completing an incomplete user profile.
/// Shown when user signs in but doesn't have required profile fields.
class CompleteProfilePage extends ConsumerStatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  ConsumerState<CompleteProfilePage> createState() =>
      _CompleteProfilePageState();
}

class _CompleteProfilePageState extends ConsumerState<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  DateTime? _birthDate;

  // Consents
  bool _termsAccepted = false;
  bool _privacyAccepted = false;
  bool _legalNoticeAccepted = false;
  bool _marketingOptIn = false;
  bool _cookiesAccepted = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTimeUtils.defaultBirthDate,
      firstDate: DateTimeUtils.minBirthDate,
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
    );

    if (picked != null) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  Future<void> _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate birth date
    final birthDateError = Validators.validateBirthDate(_birthDate);
    if (birthDateError != null) {
      _showError(birthDateError);
      return;
    }

    // Validate required consents
    if (!_termsAccepted || !_privacyAccepted || !_legalNoticeAccepted) {
      _showError(
        'You must accept the Terms, Privacy Policy, and Legal Notice.',
      );
      return;
    }

    final params = CompleteProfileFormParams(
      fullName: _fullNameController.text.trim(),
      username: Validators.normalizeUsername(_usernameController.text),
      birthDate: _birthDate!,
      termsAccepted: _termsAccepted,
      privacyAccepted: _privacyAccepted,
      legalNoticeAccepted: _legalNoticeAccepted,
      marketingOptIn: _marketingOptIn,
      cookiesAccepted: _cookiesAccepted,
    );

    await ref.read(profileControllerProvider.notifier).completeProfile(params);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileControllerProvider);
    final isLoading = profileState is ProfileUiLoading;
    final loadingMessage = profileState is ProfileUiLoading
        ? profileState.message
        : null;

    // Listen for errors
    ref.listen<ProfileUiState>(profileControllerProvider, (previous, next) {
      if (next is ProfileUiError) {
        _showError(next.message);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false, // Can't go back
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Icon(
                  Icons.person_add_outlined,
                  size: 60,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Almost there!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Please complete your profile to continue.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Loading indicator
                if (isLoading)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        if (loadingMessage != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            loadingMessage,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),

                // Full Name
                TextFormField(
                  controller: _fullNameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    prefixIcon: Icon(Icons.person_outlined),
                  ),
                  validator: Validators.validateFullName,
                ),
                const SizedBox(height: 16),

                // Username
                TextFormField(
                  controller: _usernameController,
                  textInputAction: TextInputAction.next,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Username *',
                    prefixIcon: Icon(Icons.alternate_email),
                    prefixText: '@',
                    helperText:
                        'Letters, numbers, underscores only. 3-20 characters.',
                  ),
                  validator: Validators.validateUsername,
                ),
                const SizedBox(height: 16),

                // Birth Date
                InkWell(
                  onTap: isLoading ? null : _selectBirthDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Date of Birth *',
                      prefixIcon: const Icon(Icons.cake_outlined),
                      errorText: _birthDate == null
                          ? null
                          : Validators.validateBirthDate(_birthDate),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _birthDate != null
                              ? DateTimeUtils.formatDateShort(_birthDate!)
                              : 'Select your date of birth',
                          style: _birthDate == null
                              ? theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                )
                              : null,
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You must be at least 18 years old.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                // Legal section
                Text(
                  'Legal Agreements',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Terms, Privacy, Legal Notice (required)
                _buildConsentCheckbox(
                  value:
                      _termsAccepted &&
                      _privacyAccepted &&
                      _legalNoticeAccepted,
                  onChanged: isLoading
                      ? null
                      : (value) {
                          setState(() {
                            _termsAccepted = value ?? false;
                            _privacyAccepted = value ?? false;
                            _legalNoticeAccepted = value ?? false;
                          });
                        },
                  child: Text.rich(
                    TextSpan(
                      text: 'I have read and accept the ',
                      children: [
                        TextSpan(
                          text: 'Terms and Conditions',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                        const TextSpan(text: ', '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                        const TextSpan(text: ', and '),
                        TextSpan(
                          text: 'Legal Notice',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                        const TextSpan(text: ' *'),
                      ],
                    ),
                    style: theme.textTheme.bodyMedium,
                  ),
                  theme: theme,
                ),
                const SizedBox(height: 8),

                // Marketing (optional)
                _buildConsentCheckbox(
                  value: _marketingOptIn,
                  onChanged: isLoading
                      ? null
                      : (value) {
                          setState(() {
                            _marketingOptIn = value ?? false;
                          });
                        },
                  child: Text(
                    'I want to receive marketing communications (optional)',
                    style: theme.textTheme.bodyMedium,
                  ),
                  theme: theme,
                ),
                const SizedBox(height: 8),

                // Cookies (optional)
                _buildConsentCheckbox(
                  value: _cookiesAccepted,
                  onChanged: isLoading
                      ? null
                      : (value) {
                          setState(() {
                            _cookiesAccepted = value ?? false;
                          });
                        },
                  child: Text(
                    'I accept the use of cookies (optional)',
                    style: theme.textTheme.bodyMedium,
                  ),
                  theme: theme,
                ),
                const SizedBox(height: 32),

                // Complete button
                FilledButton(
                  onPressed:
                      isLoading ||
                          !_termsAccepted ||
                          !_privacyAccepted ||
                          !_legalNoticeAccepted
                      ? null
                      : _completeProfile,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Complete Profile'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConsentCheckbox({
    required bool value,
    required void Function(bool?)? onChanged,
    required Widget child,
    required ThemeData theme,
  }) {
    return InkWell(
      onTap: onChanged != null ? () => onChanged(!value) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(value: value, onChanged: onChanged),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
