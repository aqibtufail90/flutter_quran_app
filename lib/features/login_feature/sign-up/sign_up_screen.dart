import 'package:flutter/material.dart';
import 'package:quran_app/core/animation.dart';
import 'package:quran_app/core/responsive.dart';
import 'package:quran_app/core/theme/app_theme.dart';
import 'package:quran_app/features/login_feature/widgets/auth_check_box.dart';
import 'package:quran_app/features/login_feature/widgets/auth_divider.dart';
import 'package:quran_app/features/login_feature/widgets/auth_header.dart';
import 'package:quran_app/features/login_feature/widgets/auth_text_feild.dart';
import 'package:quran_app/features/login_feature/widgets/google_button.dart';
import 'package:quran_app/features/login_feature/widgets/password_strength_bar.dart';
import 'package:quran_app/features/login_feature/widgets/primary_button.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    this.onAccountCreated,
    this.onGoogleSignIn,
    this.onSignIn,
    this.onBack,
  });

  /// Called with (name, email, password) once the form validates and terms
  /// are accepted. Wire this to Firebase Auth's
  /// `createUserWithEmailAndPassword`, then `updateDisplayName`.
  final void Function(String name, String email, String password)? onAccountCreated;

  /// Wire to Firebase Auth's Google provider sign-in flow.
  final VoidCallback? onGoogleSignIn;

  final VoidCallback? onSignIn;
  final VoidCallback? onBack;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _agreedToTerms = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) return;
    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);
    // TODO: replace with the real Firebase Auth call; this delay stands in
    // for the network round trip so the loading state is visible.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isLoading = false);

    widget.onAccountCreated?.call(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final gutter = AppSpacing.gutter * scale;
    final canSubmit = _agreedToTerms;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthHeader(
                      title: 'Create account',
                      subtitle: 'Start your journey through the Quran today.',
                      onBack: widget.onBack,
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: AuthTextField(
                        label: 'Full name',
                        icon: Icons.person_outline_rounded,
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        autofillHints: const [AutofillHints.name],
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 190),
                      child: AuthTextField(
                        label: 'Email',
                        icon: Icons.mail_outline_rounded,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: _validateEmail,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 220),
                      child: AuthTextField(
                        label: 'Password',
                        icon: Icons.lock_outline_rounded,
                        controller: _passwordController,
                        obscureText: true,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: _validatePassword,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 240),
                      child: PasswordStrengthBar(password: _passwordController.text),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 250),
                      child: AuthTextField(
                        label: 'Confirm password',
                        icon: Icons.lock_outline_rounded,
                        controller: _confirmController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) => v != _passwordController.text
                            ? 'Passwords don\'t match'
                            : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 270),
                      child: AuthCheckbox(
                        value: _agreedToTerms,
                        onChanged: (v) => setState(() => _agreedToTerms = v),
                        label: Text(
                          'I agree to the Terms of Service and Privacy Policy',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 300),
                      child: PrimaryButton(
                        label: 'Create account',
                        isLoading: _isLoading,
                        enabled: canSubmit,
                        onPressed: _submit,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 330),
                      child: const AuthDivider(label: 'or continue with'),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 360),
                      child: GoogleButton(onPressed: widget.onGoogleSignIn ?? () {}),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 390),
                      child: Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            GestureDetector(
                              onTap: widget.onSignIn,
                              child: Text(
                                'Sign in',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: AppColors.primary,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? _validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Enter your email';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
  if (!ok) return 'Enter a valid email';
  return null;
}

String? _validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Create a password';
  if (v.length < 8) return 'At least 8 characters';
  return null;
}