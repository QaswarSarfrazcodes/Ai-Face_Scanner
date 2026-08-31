import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config.dart';
import 'widgets/common_widgets.dart';

/// ════════════════════════════════════════════════════════════════
/// UPGRADE TO PRO SCREEN
/// Responsive scrollable layout with interactive plan selection,
/// clickable terms & policy links, and zero overflow.
/// ════════════════════════════════════════════════════════════════
class UpgradeToProScreen extends StatefulWidget {
  const UpgradeToProScreen({super.key});

  @override
  State<UpgradeToProScreen> createState() => _UpgradeToProScreenState();
}

class _UpgradeToProScreenState extends State<UpgradeToProScreen> {
  int _selectedPlanIndex = 1; // Default to Monthly

  final _plans = const [
    (name: 'Weekly', subText: 'Billed weekly', price: '\$1.99', period: 'week'),
    (name: 'Monthly', subText: 'Billed monthly', price: '\$4.99', period: 'month'),
    (name: 'Yearly', subText: 'Billed yearly', price: '\$19.99', period: 'year'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Close Button
            Positioned(
              top: 12,
              left: 16,
              child: IconButton(
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/home');
                  }
                },
                icon: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ),

            // Scrollable Content
            Positioned.fill(
              top: 48,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const _ScannerIllustration(),
                    const SizedBox(height: 16),

                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Face Scanner',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 26,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        _ProBadge(),
                      ],
                    ),
                    const SizedBox(height: 24),

                    const _FeatureRow(
                      emoji: '🎫',
                      icon: AssetConstants.paywallAdBlock,
                      text: 'Ad Free Experience',
                    ),
                    const SizedBox(height: 12),
                    const _FeatureRow(
                      emoji: '🚀',
                      icon: AssetConstants.paywallPerformanceEnhancement,
                      text: 'Performance Enhancement',
                    ),
                    const SizedBox(height: 12),
                    const _FeatureRow(
                      emoji: '👤',
                      icon: AssetConstants.paywallDedicatedSupport,
                      text: 'Dedicated AI Model Support',
                    ),
                    const SizedBox(height: 24),

                    // Pricing Cards
                    for (int i = 0; i < _plans.length; i++) ...[
                      _PricingCard(
                        planName: _plans[i].name,
                        subText: _plans[i].subText,
                        price: _plans[i].price,
                        period: _plans[i].period,
                        isSelected: _selectedPlanIndex == i,
                        onTap: () => setState(() => _selectedPlanIndex = i),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 8),

                    const Text(
                      'No Commitment, Cancel Anytime',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFFB8B8B8),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Upgrade Button
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✓ In-App Purchase integration coming in next release!'),
                            backgroundColor: Color(0xFF0D9488),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF5EEAD4),
                            width: 1,
                          ),
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFF5EEAD4),
                              Color(0xFF0D9488),
                              Color(0xFF06112D),
                            ],
                          ),
                        ),
                        child: const Text(
                          'UPGRADE TO PRO',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Legal Links
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => context.push('/terms'),
                          child: const Text(
                            'Terms of Service',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Color(0xFFB8B8B8),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('|', style: TextStyle(fontSize: 12, color: Colors.white54)),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/privacy-policy'),
                          child: const Text(
                            'Privacy Policy',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Color(0xFFB8B8B8),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF0D9488),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'PRO',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.bold,
          fontSize: 11,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Scanner brackets + illustration + teal scanning beam.
class _ScannerIllustration extends StatelessWidget {
  const _ScannerIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(top: 8, left: 15, child: _ScanCorner(top: true, left: true)),
          const Positioned(top: 8, right: 4, child: _ScanCorner(top: true, left: false)),
          const Positioned(bottom: 5, left: 15, child: _ScanCorner(top: false, left: true)),
          const Positioned(bottom: 5, right: 4, child: _ScanCorner(top: false, left: false)),
          Center(
            child: SizedBox(
              width: 110,
              height: 110,
              child: Image.asset(
                'assets/images/onboarding/girl.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 15,
            right: 5,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFF5EEAD4),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF0D9488),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanCorner extends StatelessWidget {
  final bool top;
  final bool left;
  const _ScanCorner({required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    const double length = 14;
    const double thickness = 2;
    return SizedBox(
      width: length,
      height: length,
      child: Stack(
        children: [
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: 0,
            child: Container(width: length, height: thickness, color: const Color(0xFF0D9488)),
          ),
          Positioned(
            top: 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            child: Container(width: thickness, height: length, color: const Color(0xFF0D9488)),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String emoji;
  final String icon;
  final String text;

  const _FeatureRow({
    required this.emoji,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValidIcon = icon.isNotEmpty && icon.contains('/');

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF1E1E1E),
          ),
          child: Center(
            child: hasValidIcon
                ? DynamicIcon(icon: icon, size: 20)
                : Text(emoji, style: const TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _PricingCard extends StatelessWidget {
  final String planName;
  final String subText;
  final String price;
  final String period;
  final bool isSelected;
  final VoidCallback onTap;

  const _PricingCard({
    required this.planName,
    required this.subText,
    required this.price,
    required this.period,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B3835) : const Color(0xFF222222),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF5EEAD4) : const Color(0xFF444444),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      planName,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isSelected ? const Color(0xFF5EEAD4) : Colors.white,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check_circle, size: 16, color: Color(0xFF5EEAD4)),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subText,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Color(0xFFB8B8B8),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '/$period',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Color(0xFFB8B8B8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}