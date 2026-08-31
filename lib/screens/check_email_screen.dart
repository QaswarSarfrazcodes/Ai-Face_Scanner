import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../api_service.dart';
import '../config.dart';
import 'widgets/common_widgets.dart';

/// ════════════════════════════════════════════════════════════════
/// CHECK YOUR EMAIL SCREEN
/// Shown after Forgot Password submits successfully. Displays the
/// email address the reset link was sent to. Same design system as
/// forgot_password_screen.dart / login_screen.dart / signup_screen.dart.
/// ════════════════════════════════════════════════════════════════

const _kGradientStart = Color(0xFF5EEAD4);
const _kGradientEnd = Color(0xFF06112D);
const _kHeadingColor = Color(0xFF0B0820);
const _kSubtitleColor = Color(0xFF6B7280);
const _kPlaceholderColor = Color(0xFFA6A6A6);
const _kLinkColor = Color(0xFF0099CC);
const _kFieldWidth = 330.0;
const _kFieldHeight = 50.0;
const _kFieldRadius = 20.0;

const _kEnvelopeWidth = 150.0;
const _kEnvelopeHeight = 130.0;
const _kEnvelopeIconSize = 130.0;
const _kEnvelopeMoveY = 45.0;


class CheckEmailScreen extends StatefulWidget {
  final String email;

  /// 'reset' (default) shows password-reset copy; 'verify' shows
  /// signup email-verification copy. Same screen, same layout — only
  /// the heading/description/expiry text changes.
  final String purpose;

  const CheckEmailScreen({
    super.key,
    required this.email,
    this.purpose = 'reset',
  });

  @override
  State<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends State<CheckEmailScreen> {
  bool _resendOnCooldown = false;
  int _cooldownSeconds = 30;

  bool get _isVerify => widget.purpose == 'verify';

  String get _heading => _isVerify ? 'Verify your Email' : 'Check your Email';

  String get _linkDescription =>
      _isVerify ? "We've sent a verification link to\n" : "We've sent a password reset link to\n";

  String get _expiryText => _isVerify
      ? 'This verification link will expire in 30 minutes.'
      : 'This reset link will expire in 30 minutes.';

  Future<void> _handleResend() async {
    if (_resendOnCooldown) return;
    setState(() => _resendOnCooldown = true);
    try {
      await ApiService().resendEmail(widget.email, purpose: widget.purpose);
    } catch (_) {
      // cooldown UI is enough feedback; no need for a snackbar here too
    }
    _tickCooldown();
  }

  void _tickCooldown() async {
    for (int i = _cooldownSeconds; i > 0; i--) {
      if (!mounted) return;
      setState(() => _cooldownSeconds = i);
      await Future.delayed(const Duration(seconds: 1));
    }
    if (!mounted) return;
    setState(() {
      _resendOnCooldown = false;
      _cooldownSeconds = 30;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 100),

              const _EnvelopeIllustration(),
              const SizedBox(height: 68),

              Text(
                _heading,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 28,
                  color: _kHeadingColor,
                ),
              ),
              const SizedBox(height: 10),

              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: _kSubtitleColor,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(text: _linkDescription),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        color: _kHeadingColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                "Didn't receive the email? Check your Spam or Junk folder.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: _kPlaceholderColor,
                ),
              ),
              const SizedBox(height: 4),

              Text(
                _expiryText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: _kPlaceholderColor,
                ),
              ),
              const SizedBox(height: 32),

              _GradientButton(
                text: 'Back to Login',
                onTap: () => context.go('/login'),
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: _handleResend,
                child: Text(
                  _resendOnCooldown
                      ? 'Resend Email (${_cooldownSeconds}s)'
                      : "Didn't receive the email? Resend",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: _resendOnCooldown ? _kPlaceholderColor : _kLinkColor,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Private gradient CTA button, scoped to this screen file (Dart
/// privacy is per-file — forgot_password_screen.dart has its own copy).
class _GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _GradientButton({
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _kFieldWidth,
        height: _kFieldHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_kFieldRadius),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [_kGradientStart, _kGradientEnd],
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// 70x70 gradient envelope illustration (matches the Figma icon).
class _EnvelopeIllustration extends StatelessWidget {
  const _EnvelopeIllustration();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, _kEnvelopeMoveY),
      child: SizedBox(
        width: _kEnvelopeWidth,
        height: _kEnvelopeHeight,
        child: Center(
          child: DynamicIcon(
            icon: AssetConstants.emailVerificationIcon,
            size: _kEnvelopeIconSize,
          ),
        ),
      ),
    );
  }
}