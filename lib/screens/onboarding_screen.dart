import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../config.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const double skipTopOffset = 16;
  static const double skipRightOffset = 20;
  static const double skipFontSize = 16;
  static const Color skipTextColor = Color(0xFF212121);
  static const double skipMoveX = 0;
  static const double skipMoveY = 0;

  static const double frameImageWidth = 230;
  static const double frameImageHeight = 230;
  static const double frameImageRadius = 20;
  static const double imageMoveX = -35;
  static const double imageMoveY = 35;

  static const double welcomeImageMoveX = 0;
  static const double welcomeImageMoveY = 70;

  static const double lockImageMoveX = 0;
  static const double lockImageMoveY = 70;

  static const double frameStageWidth = 180;
  static const double frameStageHeight = 180;

  static const double bracketLength = 40;
  static const double bracketThickness = 5.33;
  static const double topLeftBracketMoveX = -8;
  static const double topLeftBracketMoveY = 40;
  static const double topRightBracketMoveX = 8;
  static const double topRightBracketMoveY = 40;
  static const double bottomLeftBracketMoveX = -10;
  static const double bottomLeftBracketMoveY = 70;
  static const double bottomRightBracketMoveX = 10;
  static const double bottomRightBracketMoveY = 70;

  static const double scanLineHeight = 1;
  static const double scanLineSideMargin = 0;
  static const double scanLineMoveX = 0;
  static const double scanLineAreaTop = 55;
  static const double scanLineAreaBottom = 200;
  static const Duration scanLineDuration = Duration(milliseconds: 1500);

  static const double titleFontSize = 26;
  static const FontWeight titleFontWeight = FontWeight.w600;
  static const Color titleLine1Color = Color(0xFF757575);
  static const double titleMoveX = 0;
  static const double titleMoveY = 110;
  static const Color titleGradientStart = Color(0xFF0D9488);
  static const Color titleGradientEnd = Color(0xFF2DD4BF);

  static const double subtitleFontSize = 14;
  static const Color subtitleColor = Color(0xFF757575);
  static const double subtitleMoveX = 0;
  static const double subtitleMoveY = 100;
  static const double subtitleSideMargin = 32;

  static const double buttonWidth = double.infinity;
  static const double buttonHeight = 50;
  static const double buttonRadius = 28;
  static const double buttonSideMargin = 24;
  static const double buttonMoveX = 0;
  static const double buttonMoveY = -40;
  static const Color buttonColorStart = Color(0xFF0D9488);
  static const Color buttonColorEnd = Color(0xFF2DD4BF);
  static const Color getStartedButtonColorStart = Color(0xFF5EEAD4);
  static const Color getStartedButtonColorEnd = Color(0xFF06112D);

  static const double buttonTextSize = 16;
  static const double buttonIconSize = 20;
  static const Color buttonTextColor = Colors.white;

  static const double gapImageToTitle = 32;
  static const double gapTitleToSubtitle = 12;
  static const double gapSubtitleToButton = 32;
  static const double gapButtonToDots = 16;

  static const double dotSize = 8;
  static const double dotSpacing = 6;
  static const Color dotActiveColor = Color(0xFF00BFA5);
  static const Color dotInactiveColor = Color(0xFFE0E0E0);

  final PageController _pageController = PageController();
  late final AnimationController _scanController;
  int _currentPage = 0;

  final List<_OnboardingPageData> _pages = const [
    _OnboardingPageData(
      imagePath: 'assets/images/onboarding/girl.png',
      titleLine1: 'Welcome to',
      titleLine2: 'AI Face Scanner',
      subtitle:
          'Advanced AI technology to scan, identify\nand analyze facial features instantly.',
      useScanFrame: false,
      isWelcomeImage: true,
    ),
    _OnboardingPageData(
      imagePath: 'assets/images/onboarding/girl.png',
      titleLine1: 'Smart ',
      titleLine2: 'Analysis',
      subtitle:
          'Get detailed insights and analysis\nof facial features using\nadvanced AI.',
      useScanFrame: true,
      sameLineTitle: true,
    ),
    _OnboardingPageData(
      imagePath: 'assets/images/onboarding/lock.svg',
      titleLine1: 'Secure & ',
      titleLine2: 'Private',
      subtitle:
          'Your photos are processed securely and\nnever stored without your permission.',
      useScanFrame: false,
      sameLineTitle: true,
      isLockImage: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: scanLineDuration,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _proceedPastOnboarding();
    }
  }

  /// Leaves the onboarding carousel — used by both the last page's "Get
  /// Started" and the "Skip" button. Neither bypasses the paywall or the
  /// Terms acceptance gate that follow; only the carousel itself is
  /// skippable. setOnboardingDone() is set later, inside
  /// TermsAcceptanceScreen, only once the user actually agrees.
  Future<void> _proceedPastOnboarding() async {
    await context.push('/paywall');
    if (!mounted) return;
    await context.push('/terms-acceptance');
  }


  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) {
                return _buildPageBody(_pages[index], isLastPage);
              },
            ),

            if (!isLastPage) _buildSkipButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildPageBody(_OnboardingPageData data, bool isLastPage) {
    return Column(
      children: [
        const Spacer(flex: 2),
        data.useScanFrame
            ? _buildScanFrame(data.imagePath)
            : _buildPlainImage(
                data.imagePath,
                moveX: data.isWelcomeImage
                    ? welcomeImageMoveX
                    : data.isLockImage
                        ? lockImageMoveX
                        : imageMoveX,
                moveY: data.isWelcomeImage
                    ? welcomeImageMoveY
                    : data.isLockImage
                        ? lockImageMoveY
                        : imageMoveY,
              ),
        SizedBox(height: gapImageToTitle),
        _buildTitle(data.titleLine1, data.titleLine2, sameLine: data.sameLineTitle),
        SizedBox(height: gapTitleToSubtitle),
        _buildSubtitle(data.subtitle),
        SizedBox(height: gapSubtitleToButton),
        const Spacer(flex: 3),
        _buildNextButton(isLastPage),
        SizedBox(height: gapButtonToDots),
        _buildPageIndicator(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSkipButton() {
    return Positioned(
      top: skipTopOffset,
      right: skipRightOffset,
      child: Transform.translate(
        offset: const Offset(skipMoveX, skipMoveY),
        child: TextButton(
          onPressed: _proceedPastOnboarding,
          child: Text(
            'Skip',
            style: TextStyle(
              fontSize: skipFontSize,
              color: skipTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScanFrame(String imagePath) {
    return SizedBox(
      width: frameStageWidth,
      height: frameStageHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Transform.translate(
              offset: const Offset(imageMoveX, imageMoveY),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(frameImageRadius),
                child: _buildRawImage(
                  imagePath,
                  frameImageWidth,
                  frameImageHeight,
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Center(
              child: AnimatedScanLine(
                animation: _scanController,
                width: frameStageWidth - (scanLineSideMargin * 2),
                height: scanLineHeight,
                areaTop: scanLineAreaTop,
                areaBottom: scanLineAreaBottom,
                moveX: scanLineMoveX,
              ),
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            child: Transform.translate(
              offset: const Offset(topLeftBracketMoveX, topLeftBracketMoveY),
              child: CornerBracket(
                top: true,
                left: true,
                length: bracketLength,
                thickness: bracketThickness,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Transform.translate(
              offset: const Offset(topRightBracketMoveX, topRightBracketMoveY),
              child: CornerBracket(
                top: true,
                left: false,
                length: bracketLength,
                thickness: bracketThickness,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: Transform.translate(
              offset: const Offset(
                bottomLeftBracketMoveX,
                bottomLeftBracketMoveY,
              ),
              child: CornerBracket(
                top: false,
                left: true,
                length: bracketLength,
                thickness: bracketThickness,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Transform.translate(
              offset: const Offset(
                bottomRightBracketMoveX,
                bottomRightBracketMoveY,
              ),
              child: CornerBracket(
                top: false,
                left: false,
                length: bracketLength,
                thickness: bracketThickness,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlainImage(
    String imagePath, {
    double moveX = imageMoveX,
    double moveY = imageMoveY,
  }) {
    return Transform.translate(
      offset: Offset(moveX, moveY),
      child: SizedBox(
        width: frameImageWidth,
        height: frameImageHeight,
        child: _buildRawImage(imagePath, frameImageWidth, frameImageHeight),
      ),
    );
  }

  Widget _buildRawImage(String imagePath, double width, double height) {
    // Map legacy onboarding placeholders to the correct downloaded assets
    String displayPath = imagePath;
    if (imagePath == 'assets/images/onboarding/girl.png') {
      displayPath = AssetConstants.onboardingGirlFace;
    } else if (imagePath == 'assets/images/onboarding/lock.svg') {
      displayPath = AssetConstants.onboardingLockIcon;
    }

    final bool isSvg = displayPath.toLowerCase().endsWith('.svg');
    if (isSvg) {
      return SvgPicture.asset(
        displayPath,
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      displayPath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.red.shade100,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(8),
          child: Text(
            'ASSET ERROR:\n$displayPath\n\n$error',
            style: const TextStyle(fontSize: 10, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  Widget _buildTitle(String line1, String line2, {bool sameLine = false}) {
    if (sameLine) {
      return Transform.translate(
        offset: const Offset(titleMoveX, titleMoveY),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              line1,
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: titleFontWeight,
                color: titleLine1Color,
              ),
            ),
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [titleGradientStart, titleGradientEnd],
              ).createShader(bounds),
              child: Text(
                line2,
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Transform.translate(
      offset: const Offset(titleMoveX, titleMoveY),
      child: Column(
        children: [
          Text(
            line1,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: titleFontWeight,
              color: titleLine1Color,
            ),
          ),
          if (line2.isNotEmpty) ...[
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [titleGradientStart, titleGradientEnd],
              ).createShader(bounds),
              child: Text(
                line2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubtitle(String subtitle) {
    return Transform.translate(
      offset: const Offset(subtitleMoveX, subtitleMoveY),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: subtitleSideMargin),
        child: Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: subtitleFontSize,
            color: subtitleColor,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(bool isLastPage) {
    final buttonGradientColors = isLastPage
        ? [getStartedButtonColorStart, getStartedButtonColorEnd]
        : [buttonColorStart, buttonColorEnd];

    return Transform.translate(
      offset: const Offset(buttonMoveX, buttonMoveY),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: buttonSideMargin),
        child: SizedBox(
          width: buttonWidth,
          height: buttonHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: buttonGradientColors,
              ),
              borderRadius: BorderRadius.circular(buttonRadius),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(buttonRadius),
                onTap: _goToNextPage,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isLastPage ? 'Get Started' : 'Next',
                        style: TextStyle(
                          fontSize: buttonTextSize,
                          fontWeight: FontWeight.w900,
                          color: buttonTextColor,
                        ),
                      ),
                      if (!isLastPage) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward,
                          color: buttonTextColor,
                          size: buttonIconSize,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final bool isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: EdgeInsets.symmetric(horizontal: dotSpacing / 2),
          width: isActive ? dotSize * 3 : dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: isActive ? dotActiveColor : dotInactiveColor,
            borderRadius: BorderRadius.circular(dotSize),
          ),
        );
      }),
    );
  }
}

class AnimatedScanLine extends StatelessWidget {
  final Animation<double> animation;
  final double width;
  final double height;
  final double areaTop;
  final double areaBottom;
  final double moveX;

  const AnimatedScanLine({
    super.key,
    required this.animation,
    required this.width,
    required this.height,
    required this.areaTop,
    required this.areaBottom,
    this.moveX = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double top = areaTop + (areaBottom - areaTop) * animation.value;
        return Transform.translate(
          offset: Offset(moveX, top),
          child: Container(
            width: width,
            height: height,
            decoration: const BoxDecoration(
              color: Color(0xFF0D9488),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF0D9488),
                  offset: Offset(0, 1),
                  blurRadius: 4.5,
                  spreadRadius: 4,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CornerBracket extends StatelessWidget {
  final bool top;
  final bool left;
  final double length;
  final double thickness;
  const CornerBracket({
    super.key,
    required this.top,
    required this.left,
    this.length = 46,
    this.thickness = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: length,
      height: length,
      child: Stack(
        children: [
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: 0,
            child: Container(
              width: length,
              height: thickness,
              decoration: BoxDecoration(
                color: Color(0xFF0D9488),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Positioned(
            left: left ? 0 : null,
            right: left ? null : 0,
            top: 0,
            child: Container(
              width: thickness,
              height: length,
              decoration: BoxDecoration(
                color: Color(0xFF0D9488),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageData {
  final String imagePath;
  final String titleLine1;
  final String titleLine2;
  final String subtitle;
  final bool useScanFrame;
  final bool sameLineTitle;
  final bool isWelcomeImage;
  final bool isLockImage;

  const _OnboardingPageData({
    required this.imagePath,
    required this.titleLine1,
    required this.titleLine2,
    required this.subtitle,
    this.useScanFrame = false,
    this.sameLineTitle = false,
    this.isWelcomeImage = false,
    this.isLockImage = false,
  });
}
