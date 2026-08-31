import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config.dart';
import '../providers.dart';

class AdLoadingScreen extends ConsumerStatefulWidget {
  final String imagePath;
  final String? imagePath2;
  final String featureType;

  const AdLoadingScreen({
    super.key,
    required this.imagePath,
    this.imagePath2,
    required this.featureType,
  });

  @override
  ConsumerState<AdLoadingScreen> createState() => _AdLoadingScreenState();
}

class _AdLoadingScreenState extends ConsumerState<AdLoadingScreen> {
  static const int _kFallbackWaitSeconds = 3;
  static const String _rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  RewardedAd? _rewardedAd;
  bool _adFinished = false;
  bool _navigated = false;
  int _countdownSeconds = _kFallbackWaitSeconds;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    final referenceFile = widget.imagePath2 != null ? File(widget.imagePath2!) : null;
    ref.read(scanProvider.notifier).startAnalysis(
          File(widget.imagePath),
          referenceImage: referenceFile,
          featureType: widget.featureType,
        );

    final user = ref.read(authProvider);
    if (user?.isPro == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onAdFinished());
      return;
    }

    _startCountdown();
    _loadRewardedAd();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdownSeconds > 1) {
          _countdownSeconds--;
        } else {
          _countdownSeconds = 0;
          timer.cancel();
          _onAdFinished();
        }
      });
    });
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _onAdFinished();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _onAdFinished();
            },
          );
          ad.show(onUserEarnedReward: (ad, reward) {});
        },
        onAdFailedToLoad: (error) {
          // Handled smoothly by the countdown timer fallback
        },
      ),
    );
  }

  void _onAdFinished() {
    if (!mounted) return;
    _countdownTimer?.cancel();
    setState(() => _adFinished = true);
    _maybeNavigate();
  }

  void _maybeNavigate() {
    if (_adFinished && !_navigated) {
      _navigated = true;
      context.go('/scanning', extra: {
        'imagePath': widget.imagePath,
        'imagePath2': widget.imagePath2,
        'featureType': widget.featureType,
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.adBackground),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: AppSpacing.space16,
                right: AppSpacing.space16,
                child: _CountdownBadge(seconds: _countdownSeconds),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        gradient: AppGradients.adIconSquare,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.image_rounded, color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: AppSpacing.space24),
                    Text(
                      'Ad is loading...',
                      style: AppTextStyles.h4.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Text(
                      'Thank you for supporting\nour free app!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownBadge extends StatelessWidget {
  final int seconds;
  const _CountdownBadge({required this.seconds});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textPrimary.withValues(alpha: 0.4)),
      ),
      child: Text('$seconds', style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary)),
    );
  }
}
