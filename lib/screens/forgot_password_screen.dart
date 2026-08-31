import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import '../api_service.dart';
import '../utils/input_sanitizer.dart';

/// ════════════════════════════════════════════════════════════════
/// FORGOT PASSWORD SCREEN
/// Same design system as login_screen.dart / signup_screen.dart —
/// white background, Inter font, teal→navy gradient CTA, 20px
/// rounded 330x50 fields. Column + SingleChildScrollView (not
/// Positioned) for the same keyboard-safety reason noted there.
/// ════════════════════════════════════════════════════════════════

const _kGradientStart = Color(0xFF5EEAD4);
const _kGradientEnd = Color(0xFF06112D);
const _kBorderColor = Color(0xFFD9D9D9);
const _kHeadingColor = Color(0xFF0B0820);
const _kSubtitleColor = Color(0xFF6B7280);
const _kPlaceholderColor = Color(0xFFA6A6A6);
const _kLinkColor = Color(0xFF0099CC);
const _kFieldWidth = 330.0;
const _kFieldHeight = 50.0;
const _kFieldRadius = 20.0;

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetLink() async {
    final email = InputSanitizer.sanitizeEmail(_emailController.text);
    if (!InputSanitizer.isValidEmail(email)) {
      setState(() => _errorText = 'Please enter a valid email address.');
      return;
    }
    setState(() {
      _errorText = null;
      _isLoading = true;
    });

    try {
      await ApiService().forgotPassword(email);
      if (!mounted) return;
      context.push('/check-email', extra: {'email': email, 'purpose': 'reset'});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is AuthException ? e.message : 'Something went wrong. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new,
                      color: _kHeadingColor, size: 20),
                ),
              ),
              const SizedBox(height: 40),

              const Text(
                'Forgot Password',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 32,
                  color: _kHeadingColor,
                ),
              ),
              const SizedBox(height: 10),

              const Text(
                "Enter your email and we'll send you a\nlink to reset your password",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: _kSubtitleColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),

              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: _kFieldWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Email:',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: _kHeadingColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: _kFieldWidth,
                        height: _kFieldHeight,
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) {
                            if (_errorText != null) {
                              setState(() => _errorText = null);
                            }
                          },
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                            color: _kHeadingColor,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter your email',
                            hintStyle: const TextStyle(
                              fontFamily: 'Inter',
                              color: _kPlaceholderColor,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(_kFieldRadius),
                              borderSide: BorderSide(
                                color: _errorText == null
                                    ? _kBorderColor
                                    : Colors.red.shade300,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(_kFieldRadius),
                              borderSide: const BorderSide(
                                  color: _kGradientEnd, width: 1),
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(_kFieldRadius),
                              borderSide: const BorderSide(
                                  color: _kBorderColor, width: 1),
                            ),
                          ),
                        ),
                      ),
                      if (_errorText != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _errorText!,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Colors.red.shade400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              _GradientButton(
                text: 'Send Reset Link',
                isLoading: _isLoading,
                onTap: _handleSendResetLink,
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text(
                  'Back to Login',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: _kLinkColor,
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
/// privacy is per-file — check_email_screen.dart has its own copy).
class _GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool isLoading;

  const _GradientButton({
    required this.text,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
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
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Text(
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