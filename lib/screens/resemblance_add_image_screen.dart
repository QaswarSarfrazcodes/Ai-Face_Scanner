// lib/screens/resemblance_add_image_screen.dart
//
// Opens ONLY when user taps "Face Resemblance" on Home.
// Lets the user pick TWO photos (Person A + Person B) via Camera or Gallery.
// Each image goes through the existing crop_screen before being confirmed.
// Uses the app-wide design tokens from config.dart (teal / navy palette).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config.dart';

/// ────────────────────────────────────────────────────────────────────────────
/// Main screen widget
/// ────────────────────────────────────────────────────────────────────────────

class ResemblanceAddImageScreen extends StatefulWidget {
  const ResemblanceAddImageScreen({super.key});

  @override
  State<ResemblanceAddImageScreen> createState() =>
      _ResemblanceAddImageScreenState();
}

class _ResemblanceAddImageScreenState
    extends State<ResemblanceAddImageScreen> {
  // Paths after crop confirmation — null until user has cropped.
  String? _pathA;
  String? _pathB;

  // Raw picked (not yet cropped) paths — kept to show preview before crop.
  File? _rawA;
  File? _rawB;

  bool _isPicking = false;

  final ImagePicker _picker = ImagePicker();

  bool get _canContinue => _pathA != null && _pathB != null;

  // ── Permission helpers ───────────────────────────────────────────────────

  Future<bool> _ensureCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied && mounted) {
      _showPermissionSnack('Camera permission disabled. Enable it in Settings.');
      return false;
    }
    return status.isGranted;
  }

  Future<bool> _ensureGalleryPermission() async {
    final status = await Permission.photos.request();
    if (status.isPermanentlyDenied && mounted) {
      _showPermissionSnack('Photos permission disabled. Enable it in Settings.');
      return false;
    }
    return status.isGranted || status.isLimited;
  }

  void _showPermissionSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Image picking ────────────────────────────────────────────────────────

  Future<void> _pickImage({
    required ImageSource source,
    required bool isPersonA,
  }) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      // Permission gate
      final granted = source == ImageSource.camera
          ? await _ensureCameraPermission()
          : await _ensureGalleryPermission();
      if (!granted || !mounted) {
        setState(() => _isPicking = false);
        return;
      }

      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
      );
      if (picked == null || !mounted) {
        setState(() => _isPicking = false);
        return;
      }

      // Show raw image immediately
      setState(() {
        if (isPersonA) {
          _rawA = File(picked.path);
          _pathA = null; // reset crop until user confirms
        } else {
          _rawB = File(picked.path);
          _pathB = null;
        }
        _isPicking = false;
      });

      // Push to crop screen. On return, the extra carries 'croppedPath'.
      final result = await context.push<Map<String, dynamic>>(
        '/resemblance-crop',
        extra: {
          'imagePath': picked.path,
          'featureType': 'resemblance',
          'isPersonA': isPersonA,
        },
      );

      if (!mounted) return;
      if (result != null && result['croppedPath'] != null) {
        setState(() {
          if (isPersonA) {
            _pathA = result['croppedPath'] as String;
            _rawA = File(_pathA!);
          } else {
            _pathB = result['croppedPath'] as String;
            _rawB = File(_pathB!);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPicking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open $source: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ── Source bottom-sheet ──────────────────────────────────────────────────

  void _showSourceSheet({required bool isPersonA}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                isPersonA ? 'Add Photo — Person A' : 'Add Photo — Person B',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF212121),
                ),
              ),
              const SizedBox(height: 20),
              _SourceTile(
                icon: Icons.camera_alt_outlined,
                label: 'Take a Selfie',
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickImage(
                      source: ImageSource.camera, isPersonA: isPersonA);
                },
              ),
              const SizedBox(height: 12),
              _SourceTile(
                icon: Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickImage(
                      source: ImageSource.gallery, isPersonA: isPersonA);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Remove helpers ───────────────────────────────────────────────────────

  void _removeA() => setState(() {
        _rawA = null;
        _pathA = null;
      });

  void _removeB() => setState(() {
        _rawB = null;
        _pathB = null;
      });

  // ── Continue / navigation ────────────────────────────────────────────────

  void _onContinue() {
    if (!_canContinue) return;
    context.push('/ad-loading', extra: {
      'imagePath': _pathA,
      'imagePath2': _pathB,
      'featureType': 'resemblance',
    });
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _ResemblanceHeader(onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            }),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 4),
                    _SubtitleText(),
                    const SizedBox(height: 28),

                    // Person A slot
                    _ImageSlot(
                      label: 'Person A',
                      slotColor: AppColors.primaryTeal,
                      displayFile: _rawA,
                      isCropped: _pathA != null,
                      onAddTap: () => _showSourceSheet(isPersonA: true),
                      onEditTap: () => _showSourceSheet(isPersonA: true),
                      onRemoveTap: _removeA,
                    ),

                    const SizedBox(height: 20),
                    const _VsDivider(),
                    const SizedBox(height: 20),

                    // Person B slot
                    _ImageSlot(
                      label: 'Person B',
                      slotColor: const Color(0xFF7C3AED),
                      displayFile: _rawB,
                      isCropped: _pathB != null,
                      onAddTap: () => _showSourceSheet(isPersonA: false),
                      onEditTap: () => _showSourceSheet(isPersonA: false),
                      onRemoveTap: _removeB,
                    ),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            // Bottom CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: _ContinueButton(
                enabled: _canContinue,
                onPressed: _onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ResemblanceCropScreen — wraps existing crop logic but returns result back
// to ResemblanceAddImageScreen instead of proceeding to ad-loading.
// Route: /resemblance-crop
// ─────────────────────────────────────────────────────────────────────────────

class ResemblanceCropScreen extends ConsumerStatefulWidget {
  final String imagePath;
  final bool isPersonA;

  const ResemblanceCropScreen({
    super.key,
    required this.imagePath,
    required this.isPersonA,
  });

  @override
  ConsumerState<ResemblanceCropScreen> createState() =>
      _ResemblanceCropScreenState();
}

class _ResemblanceCropScreenState
    extends ConsumerState<ResemblanceCropScreen> {
  String? _croppedPath;
  bool _isCropping = false;
  bool _cropDone = false;

  @override
  void initState() {
    super.initState();
    // Auto-open cropper on screen launch
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _openCropper());
  }

  Future<void> _openCropper() async {
    if (_isCropping) return;
    setState(() => _isCropping = true);

    CroppedFile? cropped;
    try {
      cropped = await ImageCropper().cropImage(
        sourcePath: widget.imagePath,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: widget.isPersonA
                ? 'Crop — Person A'
                : 'Crop — Person B',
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
            title: widget.isPersonA ? 'Person A' : 'Person B',
            doneButtonTitle: 'Use Photo',
            cancelButtonTitle: 'Cancel',
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
          ),
        ],
      );
    } catch (_) {
      // Cropper failed — pop back without result.
      if (mounted) context.pop(null);
      return;
    }

    if (!mounted) return;

    if (cropped != null) {
      setState(() {
        _croppedPath = cropped!.path;
        _cropDone = true;
        _isCropping = false;
      });
    } else {
      // User cancelled crop → pop back without result.
      context.pop(null);
    }
  }

  void _handleConfirm() {
    if (_croppedPath == null) return;
    context.pop({'croppedPath': _croppedPath});
  }

  void _handleReset() {
    setState(() {
      _croppedPath = null;
      _cropDone = false;
    });
    _openCropper();
  }

  void _handleCancel() {
    context.pop(null);
  }

  @override
  Widget build(BuildContext context) {
    final displayPath = _croppedPath ?? widget.imagePath;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _handleCancel,
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      _cropDone
                          ? 'Review Photo'
                          : widget.isPersonA
                              ? 'Crop — Person A'
                              : 'Crop — Person B',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h3
                          .copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Preview
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(
                        AppRadius.card + 8),
                    border: Border.all(
                        color: Colors.white
                            .withValues(alpha: 0.08)),
                  ),
                  padding:
                      const EdgeInsets.all(AppSpacing.space16),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: _isCropping
                              ? const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                            AppColors.primaryTeal),
                                  ),
                                )
                              : ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(
                                          AppRadius.card),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Builder(
                                      builder: (ctx) {
                                        final cachePx = (MediaQuery.sizeOf(ctx).width *
                                                MediaQuery.devicePixelRatioOf(
                                                    ctx))
                                            .round();
                                        return Image.file(
                                          File(displayPath),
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
                      const SizedBox(height: AppSpacing.space12),
                      Text(
                        _isCropping
                            ? 'Opening crop tool…'
                            : _cropDone
                                ? 'Looks good? Use this photo, or re-crop.'
                                : 'Position your face inside the frame.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption
                            .copyWith(color: Colors.white60),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Action bar
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: _cropDone
                  ? Row(
                      children: [
                        Expanded(
                          child: _OutlineBtn(
                            label: 'Re-crop',
                            icon: Icons.refresh_rounded,
                            onPressed: _handleReset,
                          ),
                        ),
                        const SizedBox(
                            width: AppSpacing.space12),
                        Expanded(
                          flex: 2,
                          child: _GradientBtn(
                            label: widget.isPersonA
                                ? 'Use as Person A'
                                : 'Use as Person B',
                            onPressed: _handleConfirm,
                          ),
                        ),
                      ],
                    )
                  : _GradientBtn(
                      label: _isCropping
                          ? 'Opening…'
                          : 'Crop Photo',
                      onPressed:
                          _isCropping ? null : _openCropper,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ResemblanceHeader extends StatelessWidget {
  final VoidCallback onBack;
  const _ResemblanceHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 20, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new,
                size: 20, color: Color(0xFF212121)),
          ),
          const Expanded(
            child: Text(
              'Face Resemblance',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF212121),
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class _SubtitleText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5EEAD4), Color(0xFF06112D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryTeal.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.compare, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 14),
        const Text(
          'Compare Two Faces',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Upload photos for Person A & Person B.\nCrop each photo to frame the face clearly.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.55,
            color: Color(0xFF757575),
          ),
        ),
      ],
    );
  }
}

// ── Image slot (dashed placeholder / filled preview) ────────────────────────

class _ImageSlot extends StatelessWidget {
  final String label;
  final Color slotColor;
  final File? displayFile;
  final bool isCropped;
  final VoidCallback onAddTap;
  final VoidCallback onEditTap;
  final VoidCallback onRemoveTap;

  const _ImageSlot({
    required this.label,
    required this.slotColor,
    required this.displayFile,
    required this.isCropped,
    required this.onAddTap,
    required this.onEditTap,
    required this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = displayFile != null;

    return GestureDetector(
      onTap: hasImage ? null : onAddTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFFF7F9FA),
          border: hasImage
              ? Border.all(color: slotColor.withValues(alpha: 0.8), width: 2)
              : null,
        ),
        child: hasImage
            ? _FilledSlot(
                label: label,
                file: displayFile!,
                isCropped: isCropped,
                accentColor: slotColor,
                onEditTap: onEditTap,
                onRemoveTap: onRemoveTap,
              )
            : _EmptySlot(label: label, accentColor: slotColor),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  final String label;
  final Color accentColor;

  const _EmptySlot({required this.label, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: const Color(0xFFB0BEC5), radius: 20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_a_photo_outlined,
                  color: accentColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              'Add Photo — $label',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Camera or Gallery',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilledSlot extends StatelessWidget {
  final String label;
  final File file;
  final bool isCropped;
  final Color accentColor;
  final VoidCallback onEditTap;
  final VoidCallback onRemoveTap;

  const _FilledSlot({
    required this.label,
    required this.file,
    required this.isCropped,
    required this.accentColor,
    required this.onEditTap,
    required this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.file(file, fit: BoxFit.cover),
        ),
        // Dark gradient at top for legibility of overlaid chips
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.transparent
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        // Label chip
        Positioned(
          top: 10,
          left: 12,
          child: _LabelChip(label: label, color: accentColor),
        ),
        // Cropped badge
        if (isCropped)
          Positioned(
            bottom: 10,
            left: 12,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.crop, color: Colors.white, size: 12),
                  SizedBox(width: 4),
                  Text(
                    'Cropped',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        // Edit / Remove buttons
        Positioned(
          top: 8,
          right: 8,
          child: Row(
            children: [
              _RoundBtn(icon: Icons.edit_outlined, onTap: onEditTap),
              const SizedBox(width: 8),
              _RoundBtn(icon: Icons.close_rounded, onTap: onRemoveTap),
            ],
          ),
        ),
      ],
    );
  }
}

// ── VS Divider ───────────────────────────────────────────────────────────────

class _VsDivider extends StatelessWidget {
  const _VsDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x00E0E0E0), Color(0xFFE0E0E0)],
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF5EEAD4), Color(0xFF06112D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryTeal.withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'VS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE0E0E0), Color(0x00E0E0E0)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Bottom-sheet source option tile ─────────────────────────────────────────

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryTeal, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF212121),
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
          ],
        ),
      ),
    );
  }
}

// ── Continue button ──────────────────────────────────────────────────────────

class _ContinueButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  const _ContinueButton({required this.enabled, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFF5EEAD4), Color(0xFF06112D)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: enabled ? null : const Color(0xFFE0E0E0),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primaryTeal.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.compare_arrows_rounded,
                color: enabled ? Colors.white : const Color(0xFF9E9E9E),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Compare Faces',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: enabled ? Colors.white : const Color(0xFF9E9E9E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small utility widgets ────────────────────────────────────────────────────

class _LabelChip extends StatelessWidget {
  final String label;
  final Color color;
  const _LabelChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}

class _GradientBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const _GradientBtn({required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.button),
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFF5EEAD4), Color(0xFF06112D)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: enabled ? null : Colors.white24,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: enabled ? Colors.white : Colors.white54,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const _OutlineBtn(
      {required this.label, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 18),
        label: Text(
          label,
          style: AppTextStyles.button.copyWith(color: Colors.white),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white30),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button)),
        ),
      ),
    );
  }
}

// ── Dashed border painter (no external package) ──────────────────────────────

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      ));

    const dashWidth = 7.0;
    const dashGap = 5.0;

    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dashWidth), paint);
        d += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => false;
}
