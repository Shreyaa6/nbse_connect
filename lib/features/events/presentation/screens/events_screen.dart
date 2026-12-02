import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/widgets/dashed_container.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/events_store.dart';
import '../../data/models/event_item.dart';

/// Screen displaying Events list matching media_1795809244101_9ed914be.jpg,
/// media_1795809231433_1ff058e0.jpg, and search filters media_1795809259071_59bc6bf2.jpg.
class EventsScreen extends StatefulWidget {
  final bool isVerified;

  const EventsScreen({
    super.key,
    this.isVerified = true,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchWordController = TextEditingController();
  String _searchWord = '';
  String _startDate = '22nd November, 2026';
  String _endDate = '28th November, 2026';
  String _selectedDistrict = 'All';

  // All official Nagaland districts from screenshots
  static const List<String> nagalandDistricts = [
    'All',
    'State Level Event',
    'Chumoukedima',
    'Dimapur',
    'Kiphire',
    'Kohima',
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
  void initState() {
    super.initState();
    if (FirebaseService.isAvailable) {
      final now = DateTime.now();
      final fiveDaysAgo = now.subtract(const Duration(days: 5));
      _startDate = FirebaseService.formatOrdinalDate(fiveDaysAgo);
      _endDate = FirebaseService.formatOrdinalDate(now);
      final userDist = AuthService.currentUser.district.trim();
      if (userDist.isNotEmpty) {
        final matched = nagalandDistricts.cast<String?>().firstWhere(
              (d) => d!.toLowerCase() == userDist.toLowerCase(),
              orElse: () => null,
            );
        if (matched != null) {
          _selectedDistrict = matched;
        }
      }
    }
    EventsStore.loadFromFirebase();
  }

  DateTime? _parseOrdinalDate(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length < 3) return null;
    final dayDigits = parts[0].replaceAll(RegExp(r'[^0-9]'), '');
    final day = int.tryParse(dayDigits);
    final year = int.tryParse(parts[2]);
    const months = {
      'january': 1,
      'february': 2,
      'march': 3,
      'april': 4,
      'may': 5,
      'june': 6,
      'july': 7,
      'august': 8,
      'september': 9,
      'october': 10,
      'november': 11,
      'december': 12,
    };
    final month = months[parts[1].toLowerCase()];
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  @override
  void dispose() {
    _searchWordController.dispose();
    super.dispose();
  }

  /// Custom bottom sheet dropdown picker matching media_1795640862533_16491273.jpg.
  /// Constrained to show 3-4 items at once with the rest scrollable.
  void _openDistrictPicker({
    required BuildContext parentContext,
    required String currentSelection,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet(
      context: parentContext,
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
              // Drag handle pill matching media_1795640862533_16491273.jpg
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
              // Title matching screenshot
              const Text(
                'Select District',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E2229),
                ),
              ),
              const SizedBox(height: 12),
              // Scrollable list showing at once only 3-4 items (~215px height)
              SizedBox(
                height: 215,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: nagalandDistricts.length,
                  itemBuilder: (ctx, index) {
                    final district = nagalandDistricts[index];
                    final isSelected = district.toLowerCase() == currentSelection.toLowerCase();

                    return InkWell(
                      onTap: () {
                        onSelected(district);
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
                                district,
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

  void _showSearchFilterDialog() {
    final TextEditingController tempKeywordController =
        TextEditingController(text: _searchWord);
    String tempStart = _startDate;
    String tempEnd = _endDate;
    String tempDistrict = _selectedDistrict;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dialog Title matching media_1795809259071_59bc6bf2.jpg
                    const Text(
                      'Search Filters',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Option to search by words / keywords
                    const Text(
                      'Search by Words / Title',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: tempKeywordController,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        color: Color(0xFF1E2229),
                      ),
                      decoration: InputDecoration(
                        hintText: 'e.g. Constitution, Test, Kohima...',
                        hintStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Color(0xFF9CA3AF),
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF6B7280),
                          size: 22,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

                    // Starting Date of Program
                    const Text(
                      'Starting Date of Program',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _parseOrdinalDate(tempStart) ?? DateTime.now(),
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            tempStart = FirebaseService.formatOrdinalDate(picked);
                          });
                        }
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
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tempStart,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Ending Date of Program
                    const Text(
                      'Ending Date of Program',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _parseOrdinalDate(tempEnd) ?? DateTime.now(),
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            tempEnd = FirebaseService.formatOrdinalDate(picked);
                          });
                        }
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
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tempEnd,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // District dropdown opening custom bottom sheet matching media_1795640862533_16491273.jpg
                    const Text(
                      'District',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        _openDistrictPicker(
                          parentContext: dialogContext,
                          currentSelection: tempDistrict,
                          onSelected: (selected) {
                            setDialogState(() {
                              tempDistrict = selected;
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
                              tempDistrict,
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
                    const SizedBox(height: 28),

                    // Reset and Search Buttons Row
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color(0xFF2F405A),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                final defaultStart = FirebaseService.isAvailable
                                    ? FirebaseService.formatOrdinalDate(
                                        DateTime.now().subtract(const Duration(days: 5)))
                                    : '22nd November, 2026';
                                final defaultEnd = FirebaseService.isAvailable
                                    ? FirebaseService.formatOrdinalDate(DateTime.now())
                                    : '28th November, 2026';
                                final userDist = AuthService.currentUser.district.trim();
                                final defaultDistrict = (FirebaseService.isAvailable && userDist.isNotEmpty)
                                    ? (nagalandDistricts.cast<String?>().firstWhere(
                                            (d) => d!.toLowerCase() == userDist.toLowerCase(),
                                            orElse: () => null) ??
                                        'All')
                                    : 'All';
                                setDialogState(() {
                                  tempKeywordController.clear();
                                  tempStart = defaultStart;
                                  tempEnd = defaultEnd;
                                  tempDistrict = defaultDistrict;
                                });
                                setState(() {
                                  _searchWordController.clear();
                                  _searchWord = '';
                                  _startDate = defaultStart;
                                  _endDate = defaultEnd;
                                  _selectedDistrict = defaultDistrict;
                                });
                                Navigator.of(ctx).pop();
                              },
                              child: const Text(
                                'Reset',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2F405A),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _searchWord = tempKeywordController.text.trim();
                                  _searchWordController.text = _searchWord;
                                  _startDate = tempStart;
                                  _endDate = tempEnd;
                                  _selectedDistrict = tempDistrict;
                                });
                                Navigator.of(ctx).pop();
                              },
                              child: const Text(
                                'Search',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        final activeUser = user ?? AuthService.currentUser;
        final isVerified = activeUser.isVerified;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: const NbseAppBar(),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Events Heading with "Create Event" and search button matching media_1795809244101_9ed914be.jpg
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Events',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E2229),
                      ),
                    ),
                    if (isVerified)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                    // "Create Event" Button (hidden for Teachers, Center Superintendents, Form 6 Assistant, and Subject Coordinator)
                    if (AuthService.currentUser.role != 'Teacher' &&
                        !AuthService.currentUser.role.contains('Center Superintendent') &&
                        AuthService.currentUser.role != 'Form 6 Assistant' &&
                        AuthService.currentUser.role != 'Subject Coordinator') ...[
                      ElevatedButton(
                        onPressed: () async {
                          await Navigator.of(context).pushNamed(AppRoutes.createEvent);
                          if (mounted) {
                            EventsStore.loadFromFirebase();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F405A),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        ),
                        child: const Text(
                          'Create Event',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],

                    // Filter pill button that opens Search Filters modal
                    InkWell(
                      onTap: _showSearchFilterDialog,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: (_searchWord.isNotEmpty || _selectedDistrict != 'All')
                              ? const Color(0xFF2F405A)
                              : const Color(0xFFF1F5F9),
                          border: Border.all(
                            color: const Color(0xFF2F405A),
                            width: 1.4,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              color: (_searchWord.isNotEmpty || _selectedDistrict != 'All')
                                  ? Colors.white
                                  : const Color(0xFF2F405A),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Filter',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: (_searchWord.isNotEmpty || _selectedDistrict != 'All')
                                    ? Colors.white
                                    : const Color(0xFF2F405A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            if (!isVerified) ...[
              DashedContainer(
                backgroundColor: const Color(0xFFDEEBFC),
                color: const Color(0xFF2F405A),
                borderRadius: 10.0,
                strokeWidth: 1.2,
                dashLength: 5.0,
                gapLength: 4.0,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                child: const Center(
                  child: Text(
                    'Your account is under verification',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2F405A),
                    ),
                  ),
                ),
              ),
            ] else ...[
            // Date Range Dashed Container matching media_1795809244101_9ed914be.jpg
            DashedContainer(
              backgroundColor: const Color(0xFFDEEBFC),
              color: const Color(0xFF2F405A),
              borderRadius: 10.0,
              strokeWidth: 1.2,
              dashLength: 5.0,
              gapLength: 4.0,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              child: Center(
                child: Text(
                  'Between $_startDate - $_endDate',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2F405A),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Events List from EventsStore
            ValueListenableBuilder<List<EventItem>>(
              valueListenable: EventsStore.eventsNotifier,
              builder: (context, allEvents, _) {
                final filterStart = _parseOrdinalDate(_startDate);
                final filterEnd = _parseOrdinalDate(_endDate);
                final filteredEvents = allEvents.where((e) {
                  // Filter by active date range when connected to live Firebase
                  if (FirebaseService.isAvailable && filterStart != null && filterEnd != null) {
                    final evStart = _parseOrdinalDate(e.startDate.isNotEmpty ? e.startDate : e.date);
                    final evEnd = _parseOrdinalDate(e.endDate.isNotEmpty ? e.endDate : (e.startDate.isNotEmpty ? e.startDate : e.date));
                    if (evStart != null && evEnd != null) {
                      if (evEnd.isBefore(filterStart) || evStart.isAfter(filterEnd)) {
                        return false;
                      }
                    }
                  }
                  // Filter by District
                  if (_selectedDistrict != 'All') {
                    final matchDist = e.district.toLowerCase() == _selectedDistrict.toLowerCase() ||
                        (_selectedDistrict == 'State Level Event' &&
                            (e.district.toLowerCase() == 'state level event' ||
                                e.district.toLowerCase() == 'all'));
                    if (!matchDist) return false;
                  }
                  // Filter by Words / Keyword
                  if (_searchWord.isNotEmpty) {
                    final query = _searchWord.toLowerCase();
                    final matches = e.title.toLowerCase().contains(query) ||
                        e.location.toLowerCase().contains(query) ||
                        e.description.toLowerCase().contains(query) ||
                        e.activity.toLowerCase().contains(query) ||
                        e.district.toLowerCase().contains(query) ||
                        e.createdBy.toLowerCase().contains(query);
                    if (!matches) return false;
                  }
                  return true;
                }).toList();

                if (filteredEvents.isEmpty) {
                  return Column(
                    children: [
                      const SizedBox(height: 40),
                      Center(
                        child: Image.asset(
                          'assets/images/assets_empty.gif',
                          height: 300,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _searchWord.isNotEmpty
                            ? 'No events found matching "$_searchWord"'
                            : 'No events found for this filter',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchWordController.clear();
                          setState(() {
                            _searchWord = '';
                            _selectedDistrict = 'All';
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF2F405A)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Clear Filters'),
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredEvents.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (ctx, index) {
                    final event = filteredEvents[index];
                    return _buildEventCard(context, event);
                  },
                );
              },
            ),
            ],

            // Calibrated generous bottom scroll clearance for floating nav bar
            const SizedBox(height: 180),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildEventCard(BuildContext context, EventItem event) {
    if (event.imagePath == null) {
      // Dark grey card matching media_1795809244101_9ed914be.jpg
      return InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.eventDetails,
            arguments: event,
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF4A4E54),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${event.location} | ${event.date}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFD1D5DB),
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Photo card with dark bottom gradient overlay matching screenshots
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.eventDetails,
          arguments: event,
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 226,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              event.imagePath!.startsWith('http')
                  ? Image.network(
                      event.imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF2F405A),
                        child: const Center(
                          child: Icon(Icons.school, size: 60, color: Colors.white70),
                        ),
                      ),
                    )
                  : Image.asset(
                      event.imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF2F405A),
                        child: const Center(
                          child: Icon(Icons.school, size: 60, color: Colors.white70),
                        ),
                      ),
                    ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0xDD000000),
                        Color(0xFF000000),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${event.location} |\n${event.date}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          color: Colors.white70,
                          height: 1.25,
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
