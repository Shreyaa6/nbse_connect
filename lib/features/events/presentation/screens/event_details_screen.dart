import 'package:flutter/material.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';

/// Screen displaying full event details matching user uploaded screenshots
/// media_1795641474765_34e25c4e.jpg and media_1795641478857_8b1db653.jpg.
class EventDetailsScreen extends StatelessWidget {
  final String title;
  final String conductedDate;
  final String activity;
  final String eventDate;
  final String location;
  final int maleParticipants;
  final int femaleParticipants;
  final String createdBy;
  final String imagePath;

  const EventDetailsScreen({
    super.key,
    this.title = 'Listening and speaking test class\n12 arts',
    this.conductedDate = '23 November 2026',
    this.activity = 'Extracurricular',
    this.eventDate = '23rd November, 2026',
    this.location = 'Baptist Higher Secondary School\nPeren , Peren',
    this.maleParticipants = 3,
    this.femaleParticipants = 5,
    this.createdBy = 'Keheizuyile Herie',
    this.imagePath = 'assets/images/event_classroom.jpg',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const NbseAppBar(),
      extendBody: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Photo matching media_1795811562197_0b77ee6a.jpg (clean, without back and share overlays)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: imagePath.startsWith('http')
                  ? Image.network(
                      imagePath,
                      width: double.infinity,
                      height: 270,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 270,
                        color: const Color(0xFF2F405A),
                        child: const Center(
                          child: Icon(Icons.image, size: 64, color: Colors.white54),
                        ),
                      ),
                    )
                  : Image.asset(
                      imagePath,
                      width: double.infinity,
                      height: 270,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 270,
                        color: const Color(0xFF2F405A),
                        child: const Center(
                          child: Icon(Icons.image, size: 64, color: Colors.white54),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 20),

            // Event Title matching media_1795641474765_34e25c4e.jpg
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E2229),
                height: 1.25,
              ),
            ),
            const SizedBox(height: 8),

            // Conducted Subtitle
            Text(
              'This event was conducted on $conductedDate',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14.5,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E2229),
              ),
            ),
            const SizedBox(height: 28),

            // Section: Event Details
            const Text(
              'Event Details',
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E2229),
              ),
            ),
            const SizedBox(height: 20),

            // Detail 1: Activity
            _buildDetailRow(
              iconAsset: 'assets/images/event_icon_activity.png',
              fallbackIcon: Icons.sports_volleyball_outlined,
              label: 'Activity',
              value: activity,
            ),

            // Detail 2: Date
            _buildDetailRow(
              iconAsset: 'assets/images/event_icon_date.png',
              fallbackIcon: Icons.calendar_today_outlined,
              label: 'Date',
              value: eventDate,
            ),

            // Detail 3: Location
            _buildDetailRow(
              iconAsset: 'assets/images/event_icon_location.png',
              fallbackIcon: Icons.location_on_outlined,
              label: 'Location',
              value: location,
            ),

            // Detail 4: Male Participants
            _buildDetailRow(
              iconAsset: 'assets/images/event_icon_male.png',
              fallbackIcon: Icons.face,
              label: 'Male Participants',
              value: '$maleParticipants',
            ),

            // Detail 5: Female Participants
            _buildDetailRow(
              iconAsset: 'assets/images/event_icon_female.png',
              fallbackIcon: Icons.face_3_outlined,
              label: 'Female Participants',
              value: '$femaleParticipants',
            ),

            // Detail 6: Created by
            _buildDetailRow(
              iconAsset: 'assets/images/event_icon_created_by.png',
              fallbackIcon: Icons.note_add_outlined,
              label: 'Created by',
              value: createdBy,
            ),

            const SizedBox(height: 180),
          ],
        ),
      ),
      bottomNavigationBar: const NbseBottomNavBar(
        currentIndex: 1,
      ),
    );
  }

  Widget _buildDetailRow({
    required String iconAsset,
    required IconData fallbackIcon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Image.asset(
              iconAsset,
              height: 23,
              width: 23,
              fit: BoxFit.contain,
              color: const Color(0xFF1E2229),
              errorBuilder: (context, error, stackTrace) => Icon(
                fallbackIcon,
                size: 23,
                color: const Color(0xFF1E2229),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  color: Color(0xFF1E2229),
                  height: 1.35,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
