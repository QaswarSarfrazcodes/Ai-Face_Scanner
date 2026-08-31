import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashUI extends StatelessWidget {
  const SplashUI({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D4F4A),
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _SplashGridPainter()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 700;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Label(text: 'PRIVATE AI VISION'),
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFF7DFFD9),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) => Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - value)),
                              child: child,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _LogoFrame(compact: compact),
                              SizedBox(height: compact ? 28 : 36),
                              const Text(
                                'AI FACE',
                                style: TextStyle(
                                  color: Color(0xFFB8FFE7),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 4.2,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'ANALYZER',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.8,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Understand your features.\nSee your potential.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 15,
                                  height: 1.45,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const _StartupStatus(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoFrame extends StatelessWidget {
  final bool compact;

  const _LogoFrame({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 172.0 : 208.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.055),
                border: Border.all(
                  color: const Color(0xFF7DFFD9).withValues(alpha: 0.36),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SvgPicture.asset(
                'assets/images/splash_screen_main_logo.svg',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const Positioned(top: -1, left: 20, child: _CornerMark()),
          const Positioned(bottom: -1, right: 20, child: _CornerMark()),
        ],
      ),
    );
  }
}

class _CornerMark extends StatelessWidget {
  const _CornerMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 3,
      color: const Color(0xFF7DFFD9),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.58),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.8,
      ),
    );
  }
}

class _StartupStatus extends StatelessWidget {
  const _StartupStatus();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF7DFFD9),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Preparing your experience',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const _Label(text: 'SECURE'),
      ],
    );
  }
}

class _SplashGridPainter extends CustomPainter {
  const _SplashGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7DFFD9).withValues(alpha: 0.045)
      ..strokeWidth = 1;
    const spacing = 36.0;
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
