import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// Helper to request real device system permission and pick images.
class ImagePermissionHelper {
  ImagePermissionHelper._();

  static final ImagePicker _picker = ImagePicker();
  static bool _isCapturing = false;

  /// Prompts the image source picker (Gallery or Camera), requests real system permissions
  /// via OS runtime prompt, and provides a direct link to device System Settings if denied.
  static Future<XFile?> requestAccessAndPickImage(BuildContext context) async {
    // 1. Let user select source (Gallery or Camera)
    final ImageSource? chosenSource = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Image Source',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F405A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: Color(0xFF2F405A),
                  ),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                onTap: () => Navigator.of(sheetCtx).pop(ImageSource.gallery),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F405A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF2F405A),
                  ),
                ),
                title: const Text(
                  'Take Photo with Camera',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                onTap: () => Navigator.of(sheetCtx).pop(ImageSource.camera),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );

    if (chosenSource == null) return null;

    // 2. Request real OS system permission on mobile platforms
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      PermissionStatus status;
      if (chosenSource == ImageSource.camera) {
        status = await Permission.camera.request();
      } else {
        status = await Permission.photos.request();
        if (status.isDenied && Platform.isAndroid) {
          status = await Permission.storage.request();
        }
      }

      if (status.isPermanentlyDenied) {
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Permission Required',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                '${chosenSource == ImageSource.camera ? "Camera" : "Photos"} permission is denied in System Settings. Please enable it in System Settings to upload images.',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF6B7280)),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    openAppSettings();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F405A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Open System Settings',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        }
        return null;
      }

      if (status.isDenied) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${chosenSource == ImageSource.camera ? "Camera" : "Photos"} access permission was denied.',
              ),
              action: SnackBarAction(
                label: 'System Settings',
                textColor: Colors.amberAccent,
                onPressed: () => openAppSettings(),
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return null;
      }
    }

    // 3. System permission granted -> Pick image
    try {
      final XFile? image = await _picker.pickImage(
        source: chosenSource,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// Directly requests Camera permission via OS runtime prompt, captures a photo,
  /// and displays a Retake / Upload preview modal matching NBSE Officer attendance & consignment flows.
  static Future<Uint8List?> captureCameraWithPermissionAndPreview(BuildContext context) async {
    if (_isCapturing) return null;
    _isCapturing = true;
    try {
      while (true) {
        if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
          PermissionStatus status = await Permission.camera.status;
          if (!status.isGranted) {
            try {
              status = await Permission.camera.request();
            } catch (e) {
              debugPrint('Permission request error: $e');
              return null;
            }
          }
          if (status.isPermanentlyDenied) {
            if (context.mounted) {
              await showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text(
                    'Camera Permission Required',
                    style: TextStyle(fontFamily: 'Lato', fontWeight: FontWeight.bold),
                  ),
                  content: const Text(
                    'Camera permission is denied in System Settings. Please enable it to capture and upload photos.',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280))),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        openAppSettings();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F405A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Open System Settings', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            }
            return null;
          }
          if (status.isDenied) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Camera access permission is required to capture photos.'),
                  action: SnackBarAction(
                    label: 'System Settings',
                    textColor: Colors.amberAccent,
                    onPressed: () => openAppSettings(),
                  ),
                  duration: const Duration(seconds: 3),
                ),
              );
            }
            return null;
          }
        }

        XFile? captured;
        try {
          captured = await _picker.pickImage(
            source: ImageSource.camera,
            maxWidth: 1600,
            maxHeight: 1600,
            imageQuality: 85,
          );
        } catch (e) {
          debugPrint('Camera capture error: $e');
          return null;
        }

        if (captured == null || !context.mounted) return null;
        final bytes = await captured.readAsBytes();
        if (!context.mounted) return null;

        final action = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.black.withValues(alpha: 0.72),
          builder: (dialogCtx) => Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(dialogCtx).size.height * 0.65,
                      ),
                      child: Image.memory(
                        bytes,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(dialogCtx).pop('retake'),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFF2F405A), width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Retake',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2F405A),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(dialogCtx).pop('upload'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2F405A),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Upload',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        if (action == 'upload') return bytes;
        if (action != 'retake') return null;
      }
    } finally {
      _isCapturing = false;
    }
  }
}
