import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config.dart';
import '../models.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

/// Maps each [featureType] string (from home screen widgets) to the set
/// of result card keys that should be visible in the Analysis Overview.
/// An empty featureType means a full scan — show everything.
const _featureCardMap = <String, Set<String>>{
  'beauty-score': {'beauty'},
  'age-gender':   {'age', 'gender'},
  'resemblance':  {'resemblance'},
  'celebrity':    {'celebrity'},
  'face-shape':   {'face-shape'},
  'symmetry':     {'symmetry'},
};

class ResultScreen extends ConsumerWidget {
  final String featureType;

  const ResultScreen({super.key, this.featureType = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanState = ref.watch(scanProvider);
    final user = ref.watch(authProvider);

    return scanState.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: AppResultColors.brandTeal),
        ),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Text('Something went wrong: $err'),
        ),
      ),
      data: (report) {
        if (report == null) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: _ResultAppBar(avatarUrl: user?.avatarUrl),
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.face_retouching_off_outlined,
                        size: 64,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Scan Results Found',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please select a photo or scan your face to view detailed AI analysis.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Start New Scan',
                        onPressed: () => context.go('/home'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _ResultAppBar(avatarUrl: user?.avatarUrl),
          body: SafeArea(
            top: false,
            child: _ResultBody(
              report: report,
              userName: user?.name.isNotEmpty == true ? user!.name : 'User',
            ),
          ),
        );
      },
    );
  }
}

class _ResultBody extends ConsumerWidget {
  final ScanReport report;
  final String userName;

  const _ResultBody({
    required this.report,
    required this.userName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(localSavedReportsProvider);
    final isSaved = savedIds.contains(report.id);

    // featureType is now reliably stored in the report itself.
    final featureType = report.featureType;
    final analysisItems = buildAnalysisItems(report, featureType: featureType);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Feature Context Banner ────────────────────────────────
          if (featureType.isNotEmpty) ...
            [_FeatureContextBanner(featureType: featureType), const SizedBox(height: 14)],

          // ── Adaptive Hero Card ────────────────────────────────────
          _buildAdaptiveHero(report, featureType),
          const SizedBox(height: 20),

          // ── Overall Score ─────────────────────────────────────────
          const _SectionHeading(title: 'Overall Score'),
          const SizedBox(height: 12),
          _ScoreSummaryCard(
            score: report.overallScore,
            maxScore: 5.0,
            label: report.overallLabel,
            description: report.overallSummary,
          ),
          const SizedBox(height: 20),

          // ── Analysis Overview grid ────────────────────────────────
          if (analysisItems.isNotEmpty) ...
            [
              const _SectionHeading(
                title: 'Analysis Overview',
              ),
              const SizedBox(height: 12),
              _AnalysisGrid(items: analysisItems, report: report),
              const SizedBox(height: 24),
            ],

          _SaveReportButton(
            isSaved: isSaved,
            onPressed: isSaved
                ? null
                : () async {
                    final notifier =
                        ref.read(localSavedReportsProvider.notifier);
                    final wasNew = await notifier.save(report);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          wasNew
                              ? 'Report saved successfully!'
                              : 'Report already saved.',
                        ),
                        backgroundColor:
                            wasNew ? AppResultColors.brandTeal : Colors.orange,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Adaptive Hero Builder
// ─────────────────────────────────────────────────────────────────────────────

Widget _buildAdaptiveHero(ScanReport report, String featureType) {
  switch (featureType) {
    case 'celebrity':
      return _CelebrityMatchHero(report: report);
    case 'beauty-score':
      return _BeautyHero(report: report);
    case 'resemblance':
      return _ResemblanceHero(report: report);
    default:
      return _ProfileHeroCard(
        greeting: 'Hey there!',
        age: report.age.age,
        isAgePending: report.age.isPending,
        gender: report.gender.gender,
        scanDate: report.scannedAt,
        avatarAssetPath: report.imagePath,
      );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature Context Banner
// ─────────────────────────────────────────────────────────────────────────────

class _FeatureContextBanner extends StatelessWidget {
  final String featureType;
  const _FeatureContextBanner({required this.featureType});

  static const _featureMeta = <String, Map<String, dynamic>>{
    'celebrity': {
      'icon': AssetConstants.resultCelebrityLookAlike,
      'label': 'Celebrity Look Alike',
    },
    'beauty-score': {
      'icon': AssetConstants.resultBeautyScore,
      'label': 'Beauty Score',
    },
    'resemblance': {
      'icon': AssetConstants.resultFaceResemblance,
      'label': 'Face Resemblance',
    },
    'age-gender': {
      'icon': AssetConstants.resultCalendar,
      'label': 'Age & Gender Analysis',
    },
    'face-shape': {
      'icon': Icons.face_outlined,
      'label': 'Face Shape Analysis',
    },
    'symmetry': {
      'icon': AssetConstants.resultFacialSymmetry,
      'label': 'Facial Symmetry',
    },
  };

  @override
  Widget build(BuildContext context) {
    final meta = _featureMeta[featureType];
    if (meta == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.2),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D9488).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: DynamicIcon(
                icon: meta['icon'],
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Viewing: ${meta['label']}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Celebrity Match Hero  (shows unavailable state if API offline)
// ─────────────────────────────────────────────────────────────────────────────

class _CelebrityMatchHero extends StatelessWidget {
  final ScanReport report;
  const _CelebrityMatchHero({required this.report});

  @override
  Widget build(BuildContext context) {
    final match = report.celebrityMatch;
    final isUnavailable = match.verdict == 'unavailable' ||
        match.celebrityName.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2DD4BF).withValues(alpha: 0.25), width: 1.5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF042F2E)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isUnavailable
          ? _CelebrityUnavailable(imagePath: report.imagePath)
          : _CelebrityMatchContent(report: report),
    );
  }
}

class _CelebrityUnavailable extends StatelessWidget {
  final String imagePath;
  const _CelebrityUnavailable({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // User photo
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(60),
            child: SizedBox(
              width: 100,
              height: 100,
              child: imagePath.startsWith('assets/')
                  ? Image.asset(imagePath, fit: BoxFit.cover)
                  : Image.file(File(imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, st) =>
                          const Icon(Icons.face, color: Colors.white54, size: 60)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Icon(Icons.cloud_off_rounded, color: Colors.white54, size: 36),
        const SizedBox(height: 10),
        const Text(
          'Celebrity Match Unavailable',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        const Text(
          'This feature requires the AI backend server to be connected. '  
          'Results will appear here once the server is online.',
          style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CelebrityMatchContent extends StatelessWidget {
  final ScanReport report;
  const _CelebrityMatchContent({required this.report});

  @override
  Widget build(BuildContext context) {
    final match = report.celebrityMatch;
    final pct = (match.similarity * 100).round();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // User photo
            _ComparePhoto(
              imagePath: report.imagePath,
              label: 'You',
              isNetwork: false,
            ),
            Column(
              children: [
                Text(
                  '$pct%',
                  style: const TextStyle(
                    color: AppResultColors.amberAccent,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text('Match',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
            // Celebrity photo
            _ComparePhoto(
              imagePath: match.imageUrl,
              label: match.celebrityName,
              isNetwork: true,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          match.celebrityName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Your top celebrity look-alike',
          style: const TextStyle(color: Colors.white54, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ComparePhoto extends StatelessWidget {
  final String imagePath;
  final String label;
  final bool isNetwork;
  const _ComparePhoto({
    required this.imagePath,
    required this.label,
    required this.isNetwork,
  });

  @override
  Widget build(BuildContext context) {
    final img = imagePath.isNotEmpty
        ? (isNetwork
            ? Image.network(imagePath,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, st) =>
                    const Icon(Icons.person, color: Colors.white54, size: 60))
            : (imagePath.startsWith('assets/')
                ? Image.asset(imagePath, width: 90, height: 90, fit: BoxFit.cover)
                : Image.file(File(imagePath),
                    width: 90, height: 90, fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) =>
                        const Icon(Icons.person, color: Colors.white54, size: 60))))
        : const Icon(Icons.person, color: Colors.white54, size: 60);

    return Column(
      children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(45),
            child: SizedBox(width: 90, height: 90, child: img)),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Beauty Score Hero
// ─────────────────────────────────────────────────────────────────────────────

class _BeautyHero extends StatelessWidget {
  final ScanReport report;
  const _BeautyHero({required this.report});

  @override
  Widget build(BuildContext context) {
    final score = report.beautyScore.score;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2DD4BF).withValues(alpha: 0.25), width: 1.5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF042F2E)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          ProgressRing(
            progress: (score / 5.0).clamp(0.0, 1.0),
            size: 130,
            strokeWidth: 12,
            gradientColors: const [AppColors.primaryTeal, AppColors.primaryDark],
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  score.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text('/5',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Beauty Score',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _beautyLabel(score),
            style: const TextStyle(
              color: AppColors.primaryTeal,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _beautyLabel(double score) {
    if (score >= 4.5) return 'Outstanding Beauty';
    if (score >= 4.0) return 'Excellent Aesthetics';
    if (score >= 3.5) return 'Very Attractive';
    if (score >= 3.0) return 'Above Average';
    if (score >= 2.5) return 'Average';
    return 'Developing';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Face Resemblance Hero
// ─────────────────────────────────────────────────────────────────────────────

class _ResemblanceHero extends StatelessWidget {
  final ScanReport report;
  const _ResemblanceHero({required this.report});

  @override
  Widget build(BuildContext context) {
    final res = report.resemblance;
    final pct = (res.similarity * 100).round();
    final isNa = res.verdict == 'N/A' || res.similarity == 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2DD4BF).withValues(alpha: 0.25), width: 1.5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF042F2E)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ComparePhoto(
                  imagePath: report.imagePath, label: 'Person 1', isNetwork: false),
              Column(
                children: [
                  Text(
                    isNa ? 'N/A' : '$pct%',
                    style: const TextStyle(
                      color: AppColors.primaryTeal,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text('Match',
                      style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
              // Second image placeholder or actual photo
              if (report.referenceImagePath != null && report.referenceImagePath!.isNotEmpty)
                _ComparePhoto(
                  imagePath: report.referenceImagePath!,
                  label: 'Person 2',
                  isNetwork: false,
                )
              else
                Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(45),
                        color: Colors.white10,
                        border: Border.all(color: Colors.white24, width: 2),
                      ),
                      child: const Icon(Icons.person_add_alt_1_rounded,
                          color: Colors.white30, size: 40),
                    ),
                    const SizedBox(height: 6),
                    const Text('Person 2',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
            ],
          ),
          if (!isNa) ...
            [
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: res.similarity.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.white12,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                res.verdict,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          if (isNa) ...
            [
              const SizedBox(height: 12),
              const Text(
                'Upload two photos to compare facial resemblance.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
        ],
      ),
    );
  }
}

class _ResultAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? avatarUrl;

  const _ResultAppBar({this.avatarUrl});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      leadingWidth: 56,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF06112D)),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      ),
      title: const Text(
        'AI Face Scanner',
        style: TextStyle(
          color: Color(0xFF06112D),
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () => context.go('/profile'),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppResultColors.brandTeal,
              backgroundImage:
                  avatarUrl != null && avatarUrl!.isNotEmpty ? NetworkImage(avatarUrl!) : null,
              child: avatarUrl == null || avatarUrl!.isEmpty
                  ? const Icon(Icons.person, color: Colors.white, size: 20)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeroCard extends ConsumerWidget {
  final String greeting;
  final int age;
  final bool isAgePending;
  final String gender;
  final DateTime scanDate;
  final String? avatarAssetPath;

  const _ProfileHeroCard({
    required this.greeting,
    required this.age,
    required this.isAgePending,
    required this.gender,
    required this.scanDate,
    this.avatarAssetPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 152),
      padding: const EdgeInsets.fromLTRB(20, 20, 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2DD4BF).withValues(alpha: 0.25), width: 1.5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF042F2E)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -8,
            bottom: -6,
            child: SizedBox(
              width: 130,
              height: 130,
              child: avatarAssetPath != null && avatarAssetPath!.isNotEmpty
                  ? (avatarAssetPath!.startsWith('assets/')
                      ? Image.asset(avatarAssetPath!, fit: BoxFit.cover)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(65),
                          child: Image.file(
                            File(avatarAssetPath!),
                            fit: BoxFit.cover,
                            cacheWidth: 300,
                            errorBuilder: (context, error, stackTrace) =>
                                const _AvatarPlaceholder(),
                          ),
                        ))
                  : const _AvatarPlaceholder(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      '$greeting ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text('👋', style: TextStyle(fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                    children: [
                      const TextSpan(text: "You're "),
                      TextSpan(
                        text: isAgePending ? '—' : '$age',
                        style: const TextStyle(
                          color: AppResultColors.amberAccent,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const TextSpan(text: ' years old'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _HeroPill(
                      icon: gender.toLowerCase() == 'female'
                          ? Icons.female
                          : Icons.male,
                      label: gender,
                    ),
                    const SizedBox(width: 8),
                    _HeroPill(
                      icon: Icons.calendar_today,
                      label: ref.watch(settingsProvider).formatDate(scanDate),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.face_retouching_natural,
        color: Colors.white24, size: 72);
  }
}

/// One dark-teal pill badge used inside the hero card (Male / date).
class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF06112D),
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ScoreSummaryCard extends StatelessWidget {
  final double score;
  final double maxScore;
  final String label;
  final String description;

  const _ScoreSummaryCard({
    required this.score,
    required this.maxScore,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF0D9488).withValues(alpha: 0.12), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D9488).withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProgressRing(
            progress: (score / maxScore).clamp(0.0, 1.0),
            size: 92,
            strokeWidth: 9,
            gradientColors: const [AppResultColors.brandTeal, AppResultColors.brandTealDark],
            center: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: score % 1 == 0
                        ? score.toStringAsFixed(0)
                        : score.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Color(0xFF06112D),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: '/${maxScore.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppResultColors.brandTeal,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 12,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisGrid extends StatelessWidget {
  final List<AnalysisResultItem> items;
  final ScanReport report;

  const _AnalysisGrid({required this.items, required this.report});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 2-column layout: wide enough for full verdicts like
        // "86% Match with Emma Watson" and "Moderate Symmetry".
        const columns = 2;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map((item) => SizedBox(
                    width: cardWidth,
                    child: _AnalysisResultCard(
                      item: item,
                      report: report,
                    ),
                  ))
              .toList(),
        );
      },
    );
  }
}

/// One result card in the grid. Tappable — shows detail bottom sheet.
class _AnalysisResultCard extends StatelessWidget {
  final AnalysisResultItem item;
  final ScanReport report;

  const _AnalysisResultCard({required this.item, required this.report});

  void _showDetailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailBottomSheet(item: item, report: report),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showDetailSheet(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.backgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: DynamicIcon(
                      icon: item.icon,
                      color: item.accentColor,
                      size: 18,
                    ),
                  ),
                ),
                const Spacer(),
                // Tap hint chevron
                Icon(Icons.chevron_right_rounded,
                    color: Colors.grey.shade300, size: 18),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.label,
              style: const TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              item.value,
              style: TextStyle(
                color: item.accentColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              // 2-col cards have enough width; allow 2 lines for long verdicts.
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _DetailBottomSheet extends StatelessWidget {
  final AnalysisResultItem item;
  final ScanReport report;

  const _DetailBottomSheet({required this.item, required this.report});

  static const _descriptions = <String, String>{
    'Age':
        'Your estimated biological age based on facial structure analysis. '  
        'Skin texture, wrinkle depth, and bone structure contribute to this estimate.',
    'Gender':
        'Gender classification based on facial geometry including jaw width, '  
        'brow ridge prominence, and overall facial proportions.',
    'Celebrity Look Alike':
        'The celebrity whose facial geometry most closely matches yours. '  
        'This is determined by comparing key facial landmarks. '  
        'Connect the AI backend server to get your actual match.',
    'Face Shape':
        'Your dominant face shape classification based on jawline, cheekbone width, '  
        'and forehead breadth. Each shape suits different hairstyles and makeup.',
    'Face Resemblance':
        'How similar two faces are based on shared facial landmarks. '  
        'A higher percentage means more shared facial geometry.',
    'Facial Symmetry':
        'A measure of how closely your left and right facial halves mirror each other. '  
        'High symmetry is broadly associated with perceived attractiveness.',
    'Beauty Score':
        'A composite aesthetic score derived from facial symmetry, proportion '  
        'ratios, and skin analysis. Rated on a scale of 1–5.',
  };

  double? _progressValue() {
    switch (item.label) {
      case 'Facial Symmetry':
        return report.symmetry.symmetryScore.clamp(0.0, 1.0);
      case 'Beauty Score':
        return (report.beautyScore.score / 5.0).clamp(0.0, 1.0);
      case 'Face Resemblance':
        return report.resemblance.similarity.clamp(0.0, 1.0);
      case 'Celebrity Look Alike':
        return report.celebrityMatch.similarity.clamp(0.0, 1.0);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progressValue();
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Icon + Label
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: item.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: DynamicIcon(
                      icon: item.icon, color: item.accentColor, size: 22),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF06112D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Value chip
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: item.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.value,
              style: TextStyle(
                color: item.accentColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          // Progress bar (where applicable)
          if (progress != null) ...
            [
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: item.backgroundColor,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(item.accentColor),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                    color: item.accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ],
          const SizedBox(height: 16),
          // Description
          Text(
            _descriptions[item.label] ?? 'Detailed analysis for ${item.label}.',
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SaveReportButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isSaved;

  const _SaveReportButton({
    required this.onPressed,
    this.isSaved = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isSaved
              ? const LinearGradient(
                  colors: [AppColors.primaryTeal, AppColors.primaryDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : const LinearGradient(
                  colors: [
                    AppColors.primaryTeal,
                    AppColors.primaryDark,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: Text(
                isSaved ? 'Saved' : 'Save Report',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppResultColors {
  static const brandTeal = AppColors.primaryTeal;
  static const brandTealDark = AppColors.primaryDark;
  static const amberAccent = Color(0xFFFFC94D);

  static const ageBg = Color(0xFFC6FFDB);
  static const ageAccent = Color(0xFF22C55E);

  static const genderBg = Color(0xFFC4DAFC);
  static const genderAccent = Color(0xFF1A79B4);

  static const celebrityBg = AppColors.chipTeal;
  static const celebrityAccent = AppColors.primaryTeal;

  static const faceShapeBg = Color(0xFFD8C4FA);
  static const faceShapeAccent = Color(0xFF9B51E0);

  static const resemblanceBg = AppColors.chipTeal;
  static const resemblanceAccent = AppColors.primaryTeal;

  static const symmetryBg = Color(0xFFFFD19B);
  static const symmetryAccent = Color(0xFFF97316);

  static const beautyBg = AppColors.chipTeal;
  static const beautyAccent = AppColors.primaryTeal;
}

class AnalysisResultItem {
  final String label;
  final String value;
  final dynamic icon;
  final Color backgroundColor;
  final Color accentColor;
  final VoidCallback? onTap;

  const AnalysisResultItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.backgroundColor,
    required this.accentColor,
    this.onTap,
  });
}

/// Builds the list of [AnalysisResultItem]s to show in the grid.
///
/// When [featureType] is non-empty, only the cards relevant to that
/// specific feature are included. An empty [featureType] (full scan)
/// returns all 7 cards.
List<AnalysisResultItem> buildAnalysisItems(
  ScanReport report, {
  String featureType = '',
}) {
  // Full list of all possible cards, keyed by their identifier.
  final allItems = <String, AnalysisResultItem>{
    'age': AnalysisResultItem(
      label: 'Age',
      value: report.age.isPending ? 'Coming Soon' : '${report.age.age} Years',
      icon: AssetConstants.resultCalendar,
      backgroundColor: AppResultColors.ageBg,
      accentColor: AppResultColors.ageAccent,
    ),
    'gender': AnalysisResultItem(
      label: 'Gender',
      value: report.gender.gender,
      icon: report.gender.gender.toLowerCase() == 'female'
          ? Icons.female
          : AssetConstants.homeMaleSymbol,
      backgroundColor: AppResultColors.genderBg,
      accentColor: AppResultColors.genderAccent,
    ),
    'celebrity': AnalysisResultItem(
      label: 'Celebrity Look Alike',
      value: report.celebrityMatch.verdict,
      icon: AssetConstants.resultCelebrityLookAlike,
      backgroundColor: AppResultColors.celebrityBg,
      accentColor: AppResultColors.celebrityAccent,
    ),
    'face-shape': AnalysisResultItem(
      label: 'Face Shape',
      value: report.faceShape.shape,
      icon: Icons.face_outlined,
      backgroundColor: AppResultColors.faceShapeBg,
      accentColor: AppResultColors.faceShapeAccent,
    ),
    'resemblance': AnalysisResultItem(
      label: 'Face Resemblance',
      value: report.resemblance.verdict,
      icon: AssetConstants.resultFaceResemblance,
      backgroundColor: AppResultColors.resemblanceBg,
      accentColor: AppResultColors.resemblanceAccent,
    ),
    'symmetry': AnalysisResultItem(
      label: 'Facial Symmetry',
      value: report.symmetry.isPending
          ? 'Coming Soon'
          : report.symmetry.verdict,
      icon: AssetConstants.resultFacialSymmetry,
      backgroundColor: AppResultColors.symmetryBg,
      accentColor: AppResultColors.symmetryAccent,
    ),
    'beauty': AnalysisResultItem(
      label: 'Beauty Score',
      value: '${report.beautyScore.score.toStringAsFixed(1)}/5',
      icon: AssetConstants.resultBeautyScore,
      backgroundColor: AppResultColors.beautyBg,
      accentColor: AppResultColors.beautyAccent,
    ),
  };

  // Determine which keys to show.
  final visibleKeys = _featureCardMap[featureType];

  // Keys to always evaluate for full-scan filtering:
  const canonicalOrder = [
    'age', 'gender', 'celebrity', 'face-shape', 'resemblance', 'symmetry', 'beauty'
  ];

  if (visibleKeys == null || visibleKeys.isEmpty) {
    // Full-scan mode: show all cards but suppress:
    //   • resemblance if it returned N/A (no second image was uploaded)
    //   • celebrity if API returned the 'unavailable' sentinel
    return canonicalOrder
        .where((key) {
          if (key == 'resemblance' && report.resemblance.verdict == 'N/A') {
            return false;
          }
          if (key == 'celebrity' && report.celebrityMatch.verdict == 'unavailable') {
            return false;
          }
          return true;
        })
        .map((key) => allItems[key]!)
        .toList();
  }

  // Feature-focused mode: return only the relevant cards.
  return canonicalOrder
      .where((key) => visibleKeys.contains(key))
      .map((key) => allItems[key]!)
      .toList();
}