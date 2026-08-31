import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:go_router/go_router.dart';
import '../config.dart';
import 'widgets/common_widgets.dart';

/// ════════════════════════════════════════════════════════════════
/// ADD IMAGE SCREEN
/// Matches the "No Image Selected / Camera / Gallery / Result" mockup.
/// Bare back arrow on white — no AppBar (the original had a teal
/// AppBar titled "Face Beautifier" that doesn't appear in the mockup
/// and doesn't match this project's screens, so it's been removed).
/// ════════════════════════════════════════════════════════════════

const Color _kPrimaryColor = Color(0xFF00BFA5);
const Color _kSecondaryColor = Color(0xFF7C1F35);
const Color _kBackgroundColor = Colors.white;
const Color _kCardColor = Colors.white;
const Color _kSuccessColor = Color(0xFF22C55E);
const Color _kSuccessBackgroundColor = Color(0xFFDCFCE7);

class AddImageScreen extends StatefulWidget {
  final String featureType;
  const AddImageScreen({super.key, required this.featureType});

  @override
  State<AddImageScreen> createState() => _AddImageScreenState();
}

class _AddImageScreenState extends State<AddImageScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImage;
  String _resultText = 'No image selected.';
  bool _isCameraLoading = false;
  bool _isGalleryLoading = false;

  @override
  void initState() {
    super.initState();
    _requestInitialPermissions();
  }

  Future<void> _requestInitialPermissions() async {
    await [Permission.camera, Permission.photos].request();
  }

  Future<void> _openCamera() async {
    if (_isCameraLoading || _isGalleryLoading) return;
    setState(() => _isCameraLoading = true);

    final PermissionStatus status = await Permission.camera.request();
    if (!mounted) return;

    if (status.isGranted) {
      final XFile? pickedImage =
          await _imagePicker.pickImage(source: ImageSource.camera);
      if (!mounted) return;

      if (pickedImage != null) {
        setState(() {
          _selectedImage = File(pickedImage.path);
          _resultText = 'Image captured successfully.';
        });
        context.push('/crop', extra: {
          'imagePath': pickedImage.path,
          'featureType': widget.featureType,
        });
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'Camera permission is disabled. Enable it in Settings.'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: openAppSettings,
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission denied.')),
        );
      }
    }

    if (mounted) setState(() => _isCameraLoading = false);
  }

  Future<void> _openGallery() async {
    if (_isGalleryLoading || _isCameraLoading) return;
    setState(() => _isGalleryLoading = true);

    final PermissionStatus status = await Permission.photos.request();
    if (!mounted) return;

    if (status.isGranted || status.isLimited) {
      final XFile? pickedImage =
          await _imagePicker.pickImage(source: ImageSource.gallery);
      if (!mounted) return;

      if (pickedImage != null) {
        setState(() {
          _selectedImage = File(pickedImage.path);
          _resultText = 'Image selected from gallery.';
        });
        context.push('/crop', extra: {
          'imagePath': pickedImage.path,
          'featureType': widget.featureType,
        });
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'Photos permission is disabled. Enable it in Settings.'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: openAppSettings,
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photos permission denied.')),
        );
      }
    }

    if (mounted) setState(() => _isGalleryLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.black87, size: 20),
              ),
              const SizedBox(height: 12),

              _ImagePreviewCard(
                selectedImage: _selectedImage,
                primaryColor: _kPrimaryColor,
                cardColor: _kCardColor,
              ),
              const SizedBox(height: 20),

              _CameraGalleryButtons(
                isCameraLoading: _isCameraLoading,
                isGalleryLoading: _isGalleryLoading,
                onCameraTap: _openCamera,
                onGalleryTap: _openGallery,
                primaryColor: _kPrimaryColor,
                secondaryColor: _kSecondaryColor,
              ),
              const SizedBox(height: 20),

              _ResultCard(
                resultText: _resultText,
                cardColor: _kCardColor,
                successColor: _kSuccessColor,
                successBackgroundColor: _kSuccessBackgroundColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ════════════════════════════════════════════════════════════════
/// PRIVATE WIDGETS
/// ════════════════════════════════════════════════════════════════

class _ImagePreviewCard extends StatelessWidget {
  final File? selectedImage;
  final Color primaryColor;
  final Color cardColor;

  const _ImagePreviewCard({
    required this.selectedImage,
    required this.primaryColor,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.35,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: selectedImage == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: DynamicIcon(
                      icon: AssetConstants.cameraMainIcon,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No Image Selected',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose from Camera or Gallery',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Image.file(
                selectedImage!,
                fit: BoxFit.cover,
                width: double.infinity,
                cacheWidth: 1080,
              ),
            ),
    );
  }
}

class _CameraGalleryButtons extends StatelessWidget {
  final bool isCameraLoading;
  final bool isGalleryLoading;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final Color primaryColor;
  final Color secondaryColor;

  const _CameraGalleryButtons({
    required this.isCameraLoading,
    required this.isGalleryLoading,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool anyBusy = isCameraLoading || isGalleryLoading;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: anyBusy ? null : onCameraTap,
              icon: isCameraLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.camera_alt_rounded, size: 24),
              label: const Text(
                'Camera',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: primaryColor.withValues(alpha: 0.6),
                disabledForegroundColor: Colors.white70,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: anyBusy ? null : onGalleryTap,
              icon: isGalleryLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.photo_library_rounded, size: 24),
              label: const Text(
                'Gallery',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: secondaryColor.withValues(alpha: 0.6),
                disabledForegroundColor: Colors.white70,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String resultText;
  final Color cardColor;
  final Color successColor;
  final Color successBackgroundColor;

  const _ResultCard({
    required this.resultText,
    required this.cardColor,
    required this.successColor,
    required this.successBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: successBackgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: successColor,
              size: 32,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Result',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                const SizedBox(height: 5),
                Text(
                  resultText,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}