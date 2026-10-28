import 'package:flutter/material.dart';
import 'package:quran_app/core/animation.dart';
import 'package:quran_app/core/responsive.dart';
import 'package:quran_app/core/theme/app_theme.dart';
import 'package:quran_app/features/login_feature/widgets/auth_check_box.dart';
import 'package:quran_app/features/login_feature/widgets/auth_divider.dart';
import 'package:quran_app/features/login_feature/widgets/auth_header.dart';
import 'package:quran_app/features/login_feature/widgets/auth_text_feild.dart';
import 'package:quran_app/features/login_feature/widgets/google_button.dart';
import 'package:quran_app/features/login_feature/widgets/primary_button.dart';



class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.onSignedIn,
    this.onGoogleSignIn,
    this.onForgotPassword,
    this.onCreateAccount,
  });

  /// Called with (email, password) once the form validates. Wire this to
  /// Firebase Auth's `signInWithEmailAndPassword`.
  final void Function(String email, String password)? onSignedIn;

  /// Wire to Firebase Auth's Google provider sign-in flow.
  final VoidCallback? onGoogleSignIn;

  final VoidCallback? onForgotPassword;
  final VoidCallback? onCreateAccount;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);
    // TODO: replace with the real Firebase Auth call; this delay stands in
    // for the network round trip so the loading state is visible.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isLoading = false);

    widget.onSignedIn?.call(_emailController.text.trim(), _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final gutter = AppSpacing.gutter * scale;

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
                      title: 'Welcome back',
                      subtitle: 'Sign in to continue your journey through the Quran.',
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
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
                      delay: const Duration(milliseconds: 200),
                      child: AuthTextField(
                        label: 'Password',
                        icon: Icons.lock_outline_rounded,
                        controller: _passwordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        validator: _validatePassword,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 230),
                      child: Row(
                        children: [
                          Expanded(
                            child: AuthCheckbox(
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v),
                              label: Text(
                                'Remember me',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onForgotPassword,
                            child: const Text('Forgot password?'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 260),
                      child: PrimaryButton(
                        label: 'Sign in',
                        isLoading: _isLoading,
                        onPressed: _submit,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 300),
                      child: const AuthDivider(label: 'or continue with'),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 330),
                      child: GoogleButton(onPressed: widget.onGoogleSignIn ?? () {}),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 360),
                      child: Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            GestureDetector(
                              onTap: widget.onCreateAccount,
                              child: Text(
                                'Sign up',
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
  if (v.isEmpty) return 'Enter your password';
  if (v.length < 6) return 'At least 6 characters';
  return null;
}