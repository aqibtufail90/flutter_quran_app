import 'package:flutter/material.dart';
import 'package:quran_app/core/animation.dart';
import 'package:quran_app/core/responsive.dart';
import 'package:quran_app/core/theme/app_theme.dart';
import 'package:quran_app/features/login_feature/widgets/auth_header.dart';
import 'package:quran_app/features/login_feature/widgets/auth_text_feild.dart';
import 'package:quran_app/features/login_feature/widgets/primary_button.dart';



class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.onBack, this.onBackToSignIn});

  final VoidCallback? onBack;
  final VoidCallback? onBackToSignIn;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);
    // TODO: replace with the real call, e.g. Firebase Auth's
    // `sendPasswordResetEmail`. This delay stands in for the network trip.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _sent = true;
    });
  }

  Future<void> _resend() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reset link sent again')),
    );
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
              child: AnimatedSwitcher(
                duration: AppDurations.slow,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _sent
                    ? _SentState(
                        key: const ValueKey('sent'),
                        email: _emailController.text.trim(),
                        isLoading: _isLoading,
                        onResend: _resend,
                        onBackToSignIn: widget.onBackToSignIn,
                      )
                    : _RequestState(
                        key: const ValueKey('request'),
                        formKey: _formKey,
                        emailController: _emailController,
                        isLoading: _isLoading,
                        onBack: widget.onBack,
                        onSubmit: _submit,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestState extends StatelessWidget {
  const _RequestState({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.onSubmit,
    this.onBack,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onSubmit;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(
            title: 'Reset your password',
            subtitle: "Enter the email linked to your account and we'll "
                'send you a link to reset it.',
            onBack: onBack,
            icon: Icons.lock_reset_rounded,
          ),
          const SizedBox(height: AppSpacing.xxl),

          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: AuthTextField(
              label: 'Email',
              icon: Icons.mail_outline_rounded,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
              onFieldSubmitted: (_) => onSubmit(),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: PrimaryButton(
              label: 'Send reset link',
              isLoading: isLoading,
              onPressed: onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

class _SentState extends StatelessWidget {
  const _SentState({
    super.key,
    required this.email,
    required this.isLoading,
    required this.onResend,
    this.onBackToSignIn,
  });

  final String email;
  final bool isLoading;
  final VoidCallback onResend;
  final VoidCallback? onBackToSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xxxl),
        const Center(child: _PulsingCheckBadge()),
        const SizedBox(height: AppSpacing.xxl),
        FadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: Text(
            'Check your email',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FadeSlideIn(
          delay: const Duration(milliseconds: 160),
          child: Text(
            email.isEmpty
                ? "We've sent a password reset link to your email."
                : "We've sent a password reset link to\n$email",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        FadeSlideIn(
          delay: const Duration(milliseconds: 200),
          child: PrimaryButton(
            label: 'Back to sign in',
            onPressed: onBackToSignIn ?? () {},
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          delay: const Duration(milliseconds: 230),
          child: Center(
            child: TextButton(
              onPressed: isLoading ? null : onResend,
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : const Text("Didn't get it? Resend email"),
            ),
          ),
        ),
      ],
    );
  }
}

/// A checkmark inside a gold ring with a slow outward pulse — the same
/// halo language as the onboarding screen's action button, marking success
/// instead of prompting an action.
class _PulsingCheckBadge extends StatefulWidget {
  const _PulsingCheckBadge();

  @override
  State<_PulsingCheckBadge> createState() => _PulsingCheckBadgeState();
}

class _PulsingCheckBadgeState extends State<_PulsingCheckBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const diameter = 88.0;

    return SizedBox(
      width: diameter * 1.7,
      height: diameter * 1.7,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = _pulse.value;
              return Container(
                width: diameter * (1 + t * 0.5),
                height: diameter * (1 + t * 0.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withValues(alpha: 0.16 * (1 - t)),
                ),
              );
            },
          ),
          Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.goldLight, AppColors.gold],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              color: AppColors.onPrimary,
              size: 36,
            ),
          ),
        ],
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