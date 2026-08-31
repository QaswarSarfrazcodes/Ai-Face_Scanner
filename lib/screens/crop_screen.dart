// TODO(refactor): belongs in features/crop_adjust/presentation/screens/ later
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';

import '../config.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

/// Crop / Adjust Screen
/// -------------------------------------------------------------
/// Route: /crop
/// Receives the raw image path picked from Camera or Gallery, lets
/// the user launch the native crop UI (image_cropper) on demand via
/// the "Crop" action, then review the result with Reset / Continue.
/// "Cancel" (top-left) is always reachable and pops back to picking.
class CropScreen extends ConsumerStatefulWidget {
  final String imagePath;
  final String featureType;

  const CropScreen({
    super.key,
    required this.imagePath,
    required this.featureType,
  });

  @override
  ConsumerState<CropScreen> createState() => _CropScreenState();
}

enum _CropStage { preview, cropping, result }

class _CropScreenState extends ConsumerState<CropScreen> {
  String? _croppedPath;
  _CropStage _stage = _CropStage.preview;

  Future<void> _openCropper() async {
    setState(() => _stage = _CropStage.cropping);

    CroppedFile? cropped;
    String? errorMessage;
    try {
      cropped = await ImageCropper().cropImage(
        sourcePath: widget.imagePath,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Photo',
            toolbarColor: AppColors.backgroundDark,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.primaryTeal,
            statusBarLight: true,
            backgroundColor: AppColors.backgroundDark,
            cropFrameColor: AppColors.primaryTeal,
            cropGridColor: Colors.white24,
            lockAspectRatio: false,
            initAspectRatio: CropAspectRatioPreset.square,
          ),
          IOSUiSettings(
            title: 'Crop Photo',
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            rotateButtonsHidden: false,
            rotateClockwiseButtonHidden: false,
            doneButtonTitle: 'Continue',
            cancelButtonTitle: 'Cancel',
          ),
        ],
      );
    } catch (_) {
      errorMessage = 'Could not open the crop tool. Please try again.';
    }

    if (!mounted) return;
    setState(() {
      if (cropped != null) {
        _croppedPath = cropped.path;
        _stage = _CropStage.result;
      } else {
        _stage = _CropStage.preview;
      }
    });

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  void _handleReset() {
    setState(() {
      _croppedPath = null;
      _stage = _CropStage.preview;
    });
  }

  void _handleCancel() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/home');
    }
  }

  void _handleContinue() {
    final pathToUse = _croppedPath ?? widget.imagePath;
    ref.read(cropControllerProvider.notifier).setCroppedImage(pathToUse);
    context.push('/ad-loading', extra: {
      'imagePath': pathToUse,
      'featureType': widget.featureType,
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayPath = _croppedPath ?? widget.imagePath;
    final isResult = _stage == _CropStage.result;
    final isCropping = _stage == _CropStage.cropping;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isResult),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space20,
                  AppSpacing.space8,
                  AppSpacing.space20,
                  AppSpacing.space20,
                ),
                child: _buildPreviewCard(displayPath, isCropping, isResult),
              ),
            ),
            _buildActionBar(isResult, isCropping),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isResult) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space8,
        AppSpacing.space8,
        AppSpacing.space20,
        AppSpacing.space8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _handleCancel,
            tooltip: 'Cancel',
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
          Expanded(
            child: Text(
              isResult ? 'Review Your Photo' : 'Crop Your Photo',
              textAlign: TextAlign.center,
              style: AppTextStyles.h3.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(String path, bool isCropping, bool isResult) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppRadius.card + 8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isCropping
                    ? _buildProcessingIndicator(key: const ValueKey('loading'))
                    : ClipRRect(
                        key: ValueKey(path),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        child: AspectRatio(
                          aspectRatio: 1,
                          // The preview never renders wider than the screen,
                          // so decoding beyond that just wastes memory/CPU
                          // on a photo that can be several thousand px wide.
                          child: Builder(
                            builder: (context) {
                              final cachePx = (MediaQuery.sizeOf(context).width *
                                      MediaQuery.devicePixelRatioOf(context))
                                  .round();
                              return Image.file(
                                File(path),
                                fit: BoxFit.cover,
                                cacheWidth: cachePx,
                                cacheHeight: cachePx,
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Text(
            isCropping
                ? 'Opening the crop tool…'
                : isResult
                    ? 'Looks good? Continue, or reset to crop again.'
                    : 'Tap Crop to position your face inside the frame.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingIndicator({Key? key}) {
    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: const [
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
          ),
        ),
      ],
    );
  }

  Widget _buildActionBar(bool isResult, bool isCropping) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space20,
        0,
        AppSpacing.space20,
        AppSpacing.space20,
      ),
      child: isResult
          ? Row(
              children: [
                Expanded(
                  child: _SecondaryButton(
                    label: 'Reset',
                    icon: Icons.refresh_rounded,
                    onPressed: _handleReset,
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(label: 'Continue', onPressed: _handleContinue),
                ),
              ],
            )
          : PrimaryButton(
              label: isCropping ? 'Cropping…' : 'Crop',
              onPressed: isCropping ? null : _openCropper,
            ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 20),
        label: Text(label, style: AppTextStyles.button.copyWith(color: Colors.white)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white30),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
        ),
      ),
    );
  }
}
