import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/image_permission_helper.dart';
import '../../../../core/utils/location_helper.dart';
import '../../../../core/widgets/dashed_container.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Consignment Tracking screen for NBSE Officer matching media_1795962416007_ea32b596.jpg.
class ConsignmentTrackingScreen extends StatefulWidget {
  const ConsignmentTrackingScreen({super.key});

  @override
  State<ConsignmentTrackingScreen> createState() => _ConsignmentTrackingScreenState();
}

class _ConsignmentTrackingScreenState extends State<ConsignmentTrackingScreen> {
  final TextEditingController _packetsController = TextEditingController();
  Uint8List? _consignmentPhotoBytes;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _packetsController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _consignmentPhotoBytes != null &&
      _packetsController.text.trim().isNotEmpty &&
      (int.tryParse(_packetsController.text.trim()) ?? 0) > 0;

  Future<void> _captureConsignmentPhoto() async {
    final bytes = await ImagePermissionHelper.captureCameraWithPermissionAndPreview(context);
    if (bytes != null && mounted) {
      setState(() {
        _consignmentPhotoBytes = bytes;
      });
    }
  }

  Future<void> _submitConsignment() async {
    if (!_canSubmit || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    if (FirebaseService.isAvailable) {
      final now = DateTime.now();
      final user = AuthService.currentUser;
      final packets = int.tryParse(_packetsController.text.trim()) ?? 0;
      final photoUrl = await FirebaseService.uploadImageBytes(
            storagePath: 'consignments/${user.id}_${now.millisecondsSinceEpoch}.jpg',
            bytes: _consignmentPhotoBytes!,
          ) ??
          '';
      final deviceLocation = await LocationHelper.getCurrentAddress();
      await FirebaseService.firestore.collection('consignment_tracking').add({
        'date_marked': FirebaseService.formatOrdinalDate(now),
        'district': user.district,
        'dropLocations': <Map<String, dynamic>>[],
        'location': (deviceLocation != null && deviceLocation.isNotEmpty)
            ? deviceLocation
            : user.district,
        'photoURL': photoUrl,
        'time_marked': FirebaseService.formatTimeMarked(now),
        'totalPackets': packets,
        'userID': user.id,
      });
    } else {
      await Future.delayed(const Duration(milliseconds: 800));
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Consignment submitted (${_packetsController.text.trim()} packets)',
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
        ),
        backgroundColor: const Color(0xFF2F405A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      extendBody: true,
      appBar: const NbseAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 180),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Consignment Tracking',
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E2229),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track question papers consignment deliveries',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14.5,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 22),

            // Main White Card matching media_1795962416007_ea32b596.jpg
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dashed Photo Capture Box
                  InkWell(
                    onTap: _captureConsignmentPhoto,
                    borderRadius: BorderRadius.circular(12),
                    child: DashedContainer(
                      backgroundColor: Colors.white,
                      color: const Color(0xFF6B7280),
                      borderRadius: 12.0,
                      strokeWidth: 1.2,
                      dashLength: 5.5,
                      gapLength: 4.0,
                      padding: _consignmentPhotoBytes != null
                          ? const EdgeInsets.all(8)
                          : const EdgeInsets.symmetric(vertical: 54, horizontal: 20),
                      child: _consignmentPhotoBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                _consignmentPhotoBytes!,
                                width: double.infinity,
                                height: 190,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const SizedBox(
                              width: double.infinity,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.camera_alt_rounded,
                                    size: 48,
                                    color: Color(0xFF2F405A),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Click Photo of Consignment',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF1E2229),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  const Text(
                    'Total Number of Packets',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E2229),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: _packetsController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        color: Color(0xFF1E2229),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Enter total packets',
                        hintStyle: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14.5,
                          color: Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _canSubmit && !_isSubmitting ? _submitConsignment : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canSubmit ? const Color(0xFF2F405A) : const Color(0xFFBDBDBD),
                        disabledBackgroundColor: const Color(0xFFBDBDBD),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Submit',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NbseBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          MainNavigationController.switchTab(context, index);
        },
      ),
    );
  }
}
