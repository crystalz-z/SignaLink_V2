import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';

// At least 8 characters, at least one digit, at least one special
// character — checked as three independent lookaheads rather than one
// monolithic pattern so a failing password can (if ever surfaced per-rule)
// be diagnosed rule-by-rule.
final _hasDigit = RegExp(r'\d');
final _hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\/;~`]');

/// Local, offline Login/Sign Up gate (Hive-backed — see auth_provider.dart).
/// Reached from Splash's "GET STARTED" on first launch, from Sign Out, or
/// from the Scan flow when no session exists. On success, always lands on
/// Home — Loading AI/Recognition are only ever reached afterward via the
/// Scan flow, never as part of authenticating.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isSignup = false;
  bool _submitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _formError;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Live "Passwords match" feedback needs to react to either field
    // changing, not just re-validate on submit.
    _passwordController.addListener(_refreshConfirmMatch);
    _confirmPasswordController.addListener(_refreshConfirmMatch);
  }

  void _refreshConfirmMatch() {
    // Only rebuilds the small live-match hint below Confirm Password —
    // cheap enough to just setState rather than a dedicated ValueNotifier.
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _formError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      if (_isSignup) {
        await signUp(
          ref,
          name: _nameController.text.trim(),
          identifier: _identifierController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await logIn(
          ref,
          identifier: _identifierController.text.trim(),
          password: _passwordController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _formError = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _decoration(
    String label,
    ThemeData theme, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: theme.cardTheme.color,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  String? _passwordValidator(String? value) {
    final v = value ?? '';
    if (v.length < 8) return 'At least 8 characters';
    if (!_hasDigit.hasMatch(v)) return 'Include at least one digit';
    if (!_hasSpecialChar.hasMatch(v)) {
      return 'Include at least one special character';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passwordsMatch =
        _confirmPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text == _passwordController.text;

    return Scaffold(
      // Deliberately no back arrow — every path into this screen (Splash's
      // GET STARTED, Sign Out, an unauthenticated Scan tap) is a required
      // gate, not a modal to dismiss. A back button here would let someone
      // land on Home without ever actually signing in.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                // Center is required here, not decorative: this Column
                // uses CrossAxisAlignment.stretch, which would otherwise
                // force Image's width/height down to whatever tight
                // constraint it hands its children, stretching the logo to
                // the full field width instead of respecting the 72x72 it
                // was given.
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/signalink_logo.png',
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _isSignup ? 'Create your account' : 'Welcome back',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  _isSignup
                      ? 'Sign up to start recognizing ASL signs'
                      : 'Log in to continue signing',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),

                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Login')),
                    ButtonSegment(value: true, label: Text('Sign Up')),
                  ],
                  selected: {_isSignup},
                  onSelectionChanged: (selection) => setState(() {
                    _isSignup = selection.first;
                    _formError = null;
                  }),
                ),
                const SizedBox(height: 24),

                if (_formError != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _formError!,
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_isSignup) ...[
                  TextFormField(
                    controller: _nameController,
                    decoration: _decoration('Name', theme),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Name cannot be empty'
                        : null,
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _identifierController,
                  decoration: _decoration('Email or Username', theme),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Email or username cannot be empty'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: _decoration(
                    'Password',
                    theme,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                    ),
                  ),
                  validator: _passwordValidator,
                ),
                if (_isSignup) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    decoration: _decoration(
                      'Confirm Password',
                      theme,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                        ),
                        onPressed: () => setState(
                          () => _obscureConfirm = !_obscureConfirm,
                        ),
                      ),
                    ),
                    validator: (value) => value != _passwordController.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                  if (_confirmPasswordController.text.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          passwordsMatch
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          size: 16,
                          color: passwordsMatch
                              ? theme.colorScheme.primary
                              : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          passwordsMatch
                              ? 'Passwords match'
                              : 'Passwords do not match yet',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: passwordsMatch
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(_isSignup ? 'Sign Up' : 'Log In'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
