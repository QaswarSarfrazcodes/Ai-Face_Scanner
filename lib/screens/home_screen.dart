import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../config.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';


/// ════════════════════════════════════════════════════════════════
/// HOME SCREEN
/// Matches the "Hello, User 👋 / Smart Face Analysis / Popular Tools"
/// mockup. Teal gradient background, white hero + feature cards,
/// bottom nav (Home / History / Profile / Settings).
///
/// ASSET FOLDER MAP (see bottom of this comment block for the full
/// list) — per PROJECT_STRUCTURE.md §"assets/images/", the 6 feature
/// thumbnails belong in:
///     assets/images/features/
/// The hero banner photo doesn't have an existing documented
/// subfolder (only onboarding/features/results/celebrities/icons/
/// logos exist today) — this file assumes a NEW subfolder:
///     assets/images/home/
/// Add both paths to pubspec.yaml's `assets:` list once the real
/// files are dropped in.
/// ════════════════════════════════════════════════════════════════

const Color _kPrimaryTeal = Color(0xFF00BFA5);
const Color _kPrimaryDark = Color(0xFF00897B);
const Color _kHotBadge = Color(0xFFFF9800);
const Color _kNewBadge = Color(0xFF2979FF);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final List<_FeatureItem> _features = const [
    _FeatureItem(
      title: 'Celebrity Look Alike',
      remoteUrl: AssetConstants.featureCelebrity,
      badge: 'HOT',
      badgeColor: _kHotBadge,
      routeFeatureType: 'celebrity',
    ),
    _FeatureItem(
      title: 'Facial Symmetry',
      remoteUrl: AssetConstants.featureFacialSymmetry,
      badge: 'NEW',
      badgeColor: _kNewBadge,
      routeFeatureType: 'symmetry',
    ),
    _FeatureItem(
      title: 'Age &\nGender',
      remoteUrl: AssetConstants.featureAgeGender,
      badge: 'HOT',
      badgeColor: _kHotBadge,
      routeFeatureType: 'age-gender',
    ),
    _FeatureItem(
      title: 'Face\nResemblance',
      remoteUrl: AssetConstants.featureFaceResemblance,
      badge: null,
      badgeColor: null,
      routeFeatureType: 'resemblance',
    ),
    _FeatureItem(
      title: 'Face\nShape',
      remoteUrl: AssetConstants.featureFaceShape,
      badge: null,
      badgeColor: null,
      routeFeatureType: 'face-shape',
    ),
    _FeatureItem(
      title: 'Beauty\nScore',
      remoteUrl: AssetConstants.featureBeautyScore,
      badge: 'NEW',
      badgeColor: _kNewBadge,
      routeFeatureType: 'beauty-score',
    ),
  ];

  void _onFeatureTap(_FeatureItem item) {
    if (item.routeFeatureType == 'resemblance') {
      // Dual-image flow — dedicated screen for Face Resemblance
      context.push('/add-image/resemblance');
    } else {
      context.push('/add-image', extra: {'featureType': item.routeFeatureType});
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(authProvider.select((user) => user?.name)) ?? 'User';
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_kPrimaryTeal, _kPrimaryDark],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TopBar(userName: userName),
                const SizedBox(height: 30),

                _HeroCard(
                  onAnalyzeTap: () {
                    context.push('/add-image', extra: {'featureType': ''});
                  },
                ),
                const SizedBox(height: 24),

                const Text(
                  'Popular Tools',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _features.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.68, // Increased feature card box size (height) by lowering aspect ratio from 0.78 to 0.68
                  ),
                  itemBuilder: (context, index) {
                    final item = _features[index];
                    return _FeatureCard(
                      item: item,
                      onTap: () => _onFeatureTap(item),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/history');
              break;
            case 2:
              context.go('/profile');
              break;
            case 3:
              context.go('/settings');
              break;
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _kPrimaryTeal,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
        unselectedLabelStyle:
            const TextStyle(fontFamily: 'Poppins', fontSize: 12),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded), label: 'History'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

/// Simple local-asset artwork widget — reads from bundled assets folder.
/// SVGs use [SvgPicture.asset], rasters (PNG/JPG) use [Image.asset].
/// Loads instantly with zero network overhead.
class _LocalArtwork extends StatelessWidget {
  final String assetPath;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;

  const _LocalArtwork({
    required this.assetPath,
    required this.fit,
    this.alignment = Alignment.center,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (assetPath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        assetPath,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
      );
    }
    return Image.asset(
      assetPath,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => Container(
        color: Colors.grey.shade300,
        child: const Icon(Icons.image_outlined, color: Colors.grey),
      ),
    );
  }
}


class _TopBar extends StatelessWidget {
  final String userName;
  const _TopBar({required this.userName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3), // Row moved 3 points down
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Hello, $userName 👋',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => context.push('/paywall'),
                child: const DynamicIcon(icon: AssetConstants.homeCrownPro, size: 21), // Icon image size reduced by 5 points (from 26 to 21)
              ),

              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => context.push('/settings'),
                child: const Icon(Icons.settings_outlined,
                    color: Colors.white, size: 24),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onAnalyzeTap;
  const _HeroCard({required this.onAnalyzeTap});

  @override

  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Face',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: _kPrimaryDark,
                  ),
                ),
                const Text(
                  'Analysis',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: _kPrimaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Scan your face and discover\nyour beauty rights.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Color(0xFF212121),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onAnalyzeTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10), // Adjusted horizontal padding to fit button comfortably
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [_kPrimaryTeal, _kPrimaryDark],
                      ),
                    ),
                    child: const Text(
                      'Analyze Now',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          SizedBox(
            width: 110, // Reduced container box width from left side (from 125 to 110) so Analyze Now button is not affected
            height: 146, // Container height to fit enlarged image
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -23,
                  right: -8,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _kPrimaryTeal.withValues(alpha: 0.15),
                    ),
                  ),
                ),
                Positioned(
                  left: -18,
                  top: -14,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 146, // Increased hero image width by 6 points (from 135 to 141)
                      height: 201, // Increased hero image height by 6 points (from 140 to 146)
                      child: _LocalArtwork(
                        assetPath: AssetConstants.homeHeroWoman,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem {
  final String title;
  final String remoteUrl;
  final String? badge;
  final Color? badgeColor;
  final String routeFeatureType;

  const _FeatureItem({
    required this.title,
    required this.remoteUrl,
    required this.badge,
    required this.badgeColor,
    required this.routeFeatureType,
  });
}

class _FeatureCard extends StatelessWidget {
  final _FeatureItem item;
  final VoidCallback onTap;

  const _FeatureCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
                        child: SizedBox(
                          width: 72,
                          height: 74,
                          child: _LocalArtwork(
                            assetPath: item.remoteUrl,
                            fit: BoxFit.contain,
                            alignment: Alignment.center,
                            width: 72,
                            height: 74,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (item.badge != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.badgeColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            fontSize: 9,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: Color(0xFF212121),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}