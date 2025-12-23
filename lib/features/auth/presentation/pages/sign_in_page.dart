import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../providers/auth_controller.dart';

/// Sign In page with login and registration modes.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login form
  final _loginFormKey = GlobalKey<FormState>();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _loginObscurePassword = true;

  // Registration form
  final _registerFormKey = GlobalKey<FormState>();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _registerObscurePassword = true;
  bool _registerObscureConfirmPassword = true;
  DateTime? _birthDate;

  // Consents
  bool _termsAccepted = false;
  bool _privacyAccepted = false;
  bool _legalNoticeAccepted = false;
  bool _marketingOptIn = false;
  bool _cookiesAccepted = false;

  // Username validation
  String? _usernameError;
  bool _isCheckingUsername = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _usernameController.addListener(_onUsernameChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    _fullNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _onUsernameChanged() {
    final username = _usernameController.text.trim();
    final validationError = Validators.validateUsername(username);

    if (validationError != null) {
      setState(() {
        _usernameError = validationError;
        _isCheckingUsername = false;
      });
      return;
    }

    // Will check availability on form submit
    setState(() {
      _usernameError = null;
      _isCheckingUsername = false;
    });
  }

  Future<void> _signIn() async {
    if (!_loginFormKey.currentState!.validate()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _loginEmailController.text.trim(),
          password: _loginPasswordController.text,
        );

    if (success && mounted) {
      // Navigation happens automatically via router redirect
    }
  }

  Future<void> _signUp() async {
    if (!_registerFormKey.currentState!.validate()) return;

    // Validate birth date
    final birthDateError = Validators.validateBirthDate(_birthDate);
    if (birthDateError != null) {
      _showError(birthDateError);
      return;
    }

    // Validate required consents
    if (!_termsAccepted || !_privacyAccepted || !_legalNoticeAccepted) {
      _showError(
        'You must accept the Terms, Privacy Policy, and Legal Notice to register.',
      );
      return;
    }

    final params = SignUpParams(
      email: _registerEmailController.text.trim(),
      password: _registerPasswordController.text,
      fullName: _fullNameController.text.trim(),
      username: Validators.normalizeUsername(_usernameController.text),
      birthDate: _birthDate!,
      termsAccepted: _termsAccepted,
      privacyAccepted: _privacyAccepted,
      legalNoticeAccepted: _legalNoticeAccepted,
      marketingOptIn: _marketingOptIn,
      cookiesAccepted: _cookiesAccepted,
    );

    final success = await ref
        .read(authControllerProvider.notifier)
        .signUpWithProfile(params);

    if (success && mounted) {
      // Navigation happens automatically via router redirect
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthUiLoading;
    final loadingMessage = authState is AuthUiLoading
        ? authState.message
        : null;

    // Listen for errors
    ref.listen<AuthUiState>(authControllerProvider, (previous, next) {
      if (next is AuthUiError) {
        _showError(next.message);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Logo
            Icon(
              Icons.lock_outline,
              size: 60,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Tabs
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Sign In'),
                Tab(text: 'Create Account'),
              ],
            ),
            // Loading indicator
            if (isLoading)
              Padding(
                padding: const EdgeInsets.all(8.0),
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
                      Text(loadingMessage, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            // Tab views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLoginForm(theme, isLoading),
                  _buildRegistrationForm(theme, isLoading),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm(ThemeData theme, bool isLoading) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Email
            TextFormField(
              controller: _loginEmailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: Validators.validateEmail,
            ),
            const SizedBox(height: 16),
            // Password
            TextFormField(
              controller: _loginPasswordController,
              obscureText: _loginObscurePassword,
              textInputAction: TextInputAction.done,
              enabled: !isLoading,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(
                    _loginObscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _loginObscurePassword = !_loginObscurePassword;
                    });
                  },
                ),
              ),
              validator: Validators.validatePassword,
              onFieldSubmitted: (_) => _signIn(),
            ),
            const SizedBox(height: 32),
            // Sign In button
            FilledButton(
              onPressed: isLoading ? null : _signIn,
              child: const Text('Sign In'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationForm(ThemeData theme, bool isLoading) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _registerFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Email
            TextFormField(
              controller: _registerEmailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: Validators.validateEmail,
            ),
            const SizedBox(height: 16),
            // Password
            TextFormField(
              controller: _registerPasswordController,
              obscureText: _registerObscurePassword,
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              decoration: InputDecoration(
                labelText: 'Password *',
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(
                    _registerObscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _registerObscurePassword = !_registerObscurePassword;
                    });
                  },
                ),
              ),
              validator: Validators.validatePassword,
            ),
            const SizedBox(height: 16),
            // Confirm Password
            TextFormField(
              controller: _registerConfirmPasswordController,
              obscureText: _registerObscureConfirmPassword,
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              decoration: InputDecoration(
                labelText: 'Confirm Password *',
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(
                    _registerObscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _registerObscureConfirmPassword =
                          !_registerObscureConfirmPassword;
                    });
                  },
                ),
              ),
              validator: (value) => Validators.validateConfirmPassword(
                value,
                _registerPasswordController.text,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Profile Information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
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
              decoration: InputDecoration(
                labelText: 'Username *',
                prefixIcon: const Icon(Icons.alternate_email),
                prefixText: '@',
                errorText: _usernameError,
                suffixIcon: _isCheckingUsername
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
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
              'You must be at least 18 years old to register.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Legal Agreements',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Terms, Privacy, Legal Notice (required)
            _buildConsentCheckbox(
              value: _termsAccepted && _privacyAccepted && _legalNoticeAccepted,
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
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // TODO: Navigate to Terms
                        },
                    ),
                    const TextSpan(text: ', '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // TODO: Navigate to Privacy
                        },
                    ),
                    const TextSpan(text: ', and '),
                    TextSpan(
                      text: 'Legal Notice',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // TODO: Navigate to Legal Notice
                        },
                    ),
                    const TextSpan(text: ' *'),
                  ],
                ),
                style: theme.textTheme.bodyMedium,
              ),
              isRequired: true,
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
                'I accept the use of cookies for a better experience (optional)',
                style: theme.textTheme.bodyMedium,
              ),
              theme: theme,
            ),
            const SizedBox(height: 32),
            // Register button
            FilledButton(
              onPressed:
                  isLoading ||
                      !_termsAccepted ||
                      !_privacyAccepted ||
                      !_legalNoticeAccepted
                  ? null
                  : _signUp,
              child: const Text('Create Account'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentCheckbox({
    required bool value,
    required void Function(bool?)? onChanged,
    required Widget child,
    required ThemeData theme,
    bool isRequired = false,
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
