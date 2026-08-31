// TODO: implement — "Analyzing Face..." animation
// TODO(refactor): belongs in features/scanning/presentation/screens/ later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config.dart';
import '../models.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

class ScanningScreen extends ConsumerStatefulWidget {
  final String imagePath;
  final String? imagePath2;
  final String featureType;

  const ScanningScreen({
    super.key,
    required this.imagePath,
    this.imagePath2,
    required this.featureType,
  });

  @override
  ConsumerState<ScanningScreen> createState() => _ScanningScreenState();
}

class _ScanningScreenState extends ConsumerState<ScanningScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _controller.animateTo(0.90, curve: Curves.easeOutQuad);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _handleScanState(ref.read(scanProvider));
      }
    });
  }

  void _handleScanState(AsyncValue<ScanReport?> state) {
    if (_navigated) return;
    
    // Explicitly check if it has a value and is not loading
    if (state.hasValue && !state.isLoading && state.value != null) {
      _navigateToResult();
    }
  }

  void _navigateToResult() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _controller.animateTo(1.0, duration: const Duration(milliseconds: 300));
    final router = GoRouter.of(context);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        router.go('/result', extra: {
          'featureType': widget.featureType,
          'imagePath': widget.imagePath,
          'imagePath2': widget.imagePath2,
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(scanProvider, (previous, next) {
      _handleScanState(next);
    });

    final scanState = ref.watch(scanProvider);

    // Make sure we explicitly check hasError to avoid Riverpod generic subtype issues
    if (scanState.hasError) {
      return _buildErrorScreen(scanState.error.toString());
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.space8),
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 28, color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => ProgressRing(
                          progress: _controller.value,
                          size: 200,
                          strokeWidth: 12,
                          center: Text(
                            '${(_controller.value * 100).round()}%',
                            style: AppTextStyles.h2,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space32),
                      Text('Analyzing Face...', style: AppTextStyles.h4),
                      const SizedBox(height: AppSpacing.space8),
                      Text('Please wait a moment', style: AppTextStyles.body),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String message) {
    final bool isNoFace = message.contains('No face detected');
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 28, color: AppColors.textPrimary),
                onPressed: () {
                  ref.read(scanProvider.notifier).reset();
                  Navigator.of(context).maybePop();
                },
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.face_retouching_off_rounded,
                          color: Colors.redAccent,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space24),
                      Text(
                        isNoFace ? 'No Face Detected' : 'Analysis Failed',
                        style: AppTextStyles.h3,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.space12),
                      Text(
                        isNoFace
                            ? 'Please ensure the photo is well-lit and your full face is visible without obstructions.'
                            : 'Could not complete face analysis. Please check your network and try again.',
                        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.space32),
                      SizedBox(
                        width: 200,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(scanProvider.notifier).reset();
                            Navigator.of(context).maybePop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Try Another Photo',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
