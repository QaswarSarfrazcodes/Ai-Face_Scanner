import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config.dart';
import '../routes.dart';
import '../storage_service.dart';
import 'terms_of_service_screen.dart';
import 'widgets/common_widgets.dart';

/// Shown once during onboarding. The user must tick the checkbox before
/// Continue is enabled — completing this marks the first-run flow as done.
class TermsAcceptanceScreen extends StatefulWidget {
  const TermsAcceptanceScreen({super.key});

  @override
  State<TermsAcceptanceScreen> createState() => _TermsAcceptanceScreenState();
}

class _TermsAcceptanceScreenState extends State<TermsAcceptanceScreen> {
  bool _agreed = false;

  Future<void> _handleContinue() async {
    await StorageService.instance.setOnboardingDone();
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Terms & Conditions'),
      body: SafeArea(
        child: Column(
          children: [
            // ── Scrollable content ─────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space16,
                  AppSpacing.space16,
                  AppSpacing.space16,
                  0,
                ),
                child: const TermsOfServiceBody(),
              ),
            ),

            // ── Fixed bottom action bar ────────────────────────────────
            _BottomBar(
              agreed: _agreed,
              onToggle: () => setState(() => _agreed = !_agreed),
              onContinue: _agreed ? _handleContinue : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom action bar — checkbox + Continue button
// ─────────────────────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final bool agreed;
  final VoidCallback onToggle;
  final VoidCallback? onContinue;

  const _BottomBar({
    required this.agreed,
    required this.onToggle,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space16,
        14,
        AppSpacing.space16,
        AppSpacing.space20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Agree row
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: agreed
                    ? const Color(0xFF0D4F4A).withValues(alpha: 0.06)
                    : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: agreed
                      ? const Color(0xFF0D4F4A).withValues(alpha: 0.4)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: agreed,
                      activeColor: const Color(0xFF0D4F4A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (_) => onToggle(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'I have read and agree to the Terms & Conditions and Privacy Policy',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: agreed
                            ? const Color(0xFF0D4F4A)
                            : const Color(0xFF374151),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.space12),

          // Continue button
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: agreed ? 1.0 : 0.45,
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: agreed
                      ? const LinearGradient(
                          colors: [Color(0xFF0D4F4A), Color(0xFF0F766E)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFFD1D5DB), Color(0xFFD1D5DB)],
                        ),
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: ElevatedButton(
                  onPressed: onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
