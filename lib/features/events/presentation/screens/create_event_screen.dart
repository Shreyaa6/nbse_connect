import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/image_permission_helper.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';
import '../../data/events_store.dart';
import '../../data/models/event_item.dart';

/// Screen for creating a new event matching official screenshots
/// media_1795809251532_3e19861d.jpg and media_1795809256057_654b5274.jpg.
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _venueController = TextEditingController();
  final TextEditingController _maleController = TextEditingController(text: '0');
  final TextEditingController _femaleController = TextEditingController(text: '0');

  String? _startDate;
  String? _endDate;
  String? _selectedActivity;
  String _selectedDistrict = 'Kohima';
  String? _pickedImagePath;
  Uint8List? _pickedImageBytes;
  bool _isSubmitting = false;

  static const List<String> _activities = [
    'Extracurricular',
    'Academic',
    'Sports',
    'Cultural',
    'Assembly',
    'Other',
  ];

  static const List<String> _districts = [
    'Kohima',
    'State Level Event',
    'Chumoukedima',
    'Dimapur',
    'Kiphire',
    'Longleng',
    'Mokokchung',
    'Mon',
    'Niuland',
    'Noklak',
    'Peren',
    'Phek',
    'Shamator',
    'Tuensang',
    'Tseminyü',
    'Wokha',
    'Zünheboto',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _venueController.dispose();
    _maleController.dispose();
    _femaleController.dispose();
    super.dispose();
  }

  void _openCustomPicker({
    required String title,
    required List<String> items,
    required String? currentSelection,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (modalCtx) {
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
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
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 215,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (ctx, index) {
                    final item = items[index];
                    final isSelected =
                        item.toLowerCase() == (currentSelection ?? '').toLowerCase();

                    return InkWell(
                      onTap: () {
                        onSelected(item);
                        Navigator.of(modalCtx).pop();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 14.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF2BB673)
                                      : const Color(0xFF1E2229),
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check,
                                color: Color(0xFF2BB673),
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2F405A),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E2229),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final formatted = FirebaseService.formatOrdinalDate(picked);
        if (isStart) {
          _startDate = formatted;
        } else {
          _endDate = formatted;
        }
      });
    }
  }

  Future<void> _onSubmit() async {
    if (_isSubmitting) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an Event Name'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final now = DateTime.now();
    final todayStr = FirebaseService.formatOrdinalDate(now);
    final user = AuthService.currentUser;
    String? imageUrl = _pickedImagePath;

    if (FirebaseService.isAvailable && _pickedImageBytes != null) {
      final uploaded = await FirebaseService.uploadImageBytes(
        storagePath: 'events/${user.id}_${now.millisecondsSinceEpoch}.jpg',
        bytes: _pickedImageBytes!,
      ).catchError((_) => null);
      if (uploaded != null && uploaded.isNotEmpty) {
        imageUrl = uploaded;
      }
    }

    final newEvent = EventItem(
      id: 'event-${now.millisecondsSinceEpoch}',
      title: name,
      description: _descController.text.trim(),
      location: _venueController.text.trim().isEmpty
          ? 'School Campus, $_selectedDistrict'
          : '${_venueController.text.trim()} , $_selectedDistrict',
      district: _selectedDistrict,
      date: _startDate ?? todayStr,
      startDate: _startDate ?? todayStr,
      endDate: _endDate ?? (_startDate ?? todayStr),
      activity: _selectedActivity ?? 'Extracurricular',
      maleParticipants: int.tryParse(_maleController.text.trim()) ?? 0,
      femaleParticipants: int.tryParse(_femaleController.text.trim()) ?? 0,
      imagePath: imageUrl ?? (FirebaseService.isAvailable ? null : 'assets/images/event_classroom.jpg'),
      createdBy: user.name,
    );

    EventsStore.addEvent(newEvent);

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Event created successfully!'),
        backgroundColor: Color(0xFF1DB18D),
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      appBar: const NbseAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Title matching screenshot
              const Text(
                'Create Event',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E2229),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Please make sure all the required fields are properly filled.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF4B5563),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 20),

              // Image Picker Area with Permission Prompt matching media_1795809251532_3e19861d.jpg
              InkWell(
                onTap: () async {
                  if (_pickedImageBytes != null || _pickedImagePath != null) {
                    setState(() {
                      _pickedImageBytes = null;
                      _pickedImagePath = null;
                    });
                    return;
                  }
                  final file = await ImagePermissionHelper.requestAccessAndPickImage(context);
                  if (file != null) {
                    final bytes = await file.readAsBytes();
                    setState(() {
                      _pickedImageBytes = bytes;
                      _pickedImagePath = file.path;
                    });
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFD1D5DB),
                      width: 1.2,
                    ),
                  ),
                  child: (_pickedImageBytes != null || _pickedImagePath != null)
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: _pickedImageBytes != null
                                  ? Image.memory(
                                      _pickedImageBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      _pickedImagePath!,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _pickedImageBytes = null;
                                    _pickedImagePath = null;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Image.asset(
                            'assets/images/assets_img.png',
                            width: 68,
                            height: 68,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.insert_photo_outlined,
                              size: 56,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 22),

              // Event Name
              const Text(
                'Event Name',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  color: Color(0xFF1E2229),
                ),
                decoration: InputDecoration(
                  hintText: 'Enter Event Name',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    color: Color(0xFF9CA3AF),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF2F405A), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Description
              const Text(
                'Description',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                minLines: 3,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  color: Color(0xFF1E2229),
                ),
                decoration: InputDecoration(
                  hintText: 'Enter Event Description',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    color: Color(0xFF9CA3AF),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF2F405A), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Starting Date & Ending Date Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Starting Date',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickDate(isStart: true),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFD1D5DB), width: 1.2),
                            ),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _startDate ?? 'Select Date',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14.5,
                                color: _startDate != null
                                    ? const Color(0xFF1E2229)
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ending Date',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickDate(isStart: false),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFD1D5DB), width: 1.2),
                            ),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _endDate ?? 'Select Date',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14.5,
                                color: _endDate != null
                                    ? const Color(0xFF1E2229)
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Activities Dropdown (opening custom 3-4 item bottom sheet)
              const Text(
                'Activities',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  _openCustomPicker(
                    title: 'Select Activity',
                    items: _activities,
                    currentSelection: _selectedActivity,
                    onSelected: (val) {
                      setState(() {
                        _selectedActivity = val;
                      });
                    },
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 50,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD1D5DB), width: 1.2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedActivity ?? 'Select option',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          color: _selectedActivity != null
                              ? const Color(0xFF1E2229)
                              : const Color(0xFF9CA3AF),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF64748B),
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Venue / Place
              const Text(
                'Venue / Place',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _venueController,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  color: Color(0xFF1E2229),
                ),
                decoration: InputDecoration(
                  hintText: 'Enter Venue / Place',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    color: Color(0xFF9CA3AF),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF2F405A), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // District Dropdown (opening custom 3-4 item bottom sheet)
              const Text(
                'District',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  _openCustomPicker(
                    title: 'Select District',
                    items: _districts,
                    currentSelection: _selectedDistrict,
                    onSelected: (val) {
                      setState(() {
                        _selectedDistrict = val;
                      });
                    },
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 50,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD1D5DB), width: 1.2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDistrict,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1E2229),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF64748B),
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Male & Female Participants Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Male Participants',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _maleController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            color: Color(0xFF1E2229),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF2F405A), width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Female Participants',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _femaleController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            color: Color(0xFF1E2229),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF2F405A), width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Submit Button matching screenshot
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F405A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _onSubmit,
                  child: const Text(
                    'Submit',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Calibrated generous bottom scroll clearance for floating nav bar
              const SizedBox(height: 180),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NbseBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          MainNavigationController.switchTab(context, index);
        },
      ),
    );
  }
}
