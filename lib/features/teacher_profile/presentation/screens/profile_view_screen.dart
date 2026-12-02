import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/dashed_container.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../auth/data/models/user_model.dart';

/// Screen displaying teacher profile details matching media_1795644578125_fa27edb4.png
/// and media_1795644578126_c1b94d09.png.
class ProfileViewScreen extends StatelessWidget {
  const ProfileViewScreen({super.key});

  ImageProvider _resolveAvatarImage(UserModel user) {
    if (user.photoBytes != null) return MemoryImage(user.photoBytes!);
    if (user.photoPath != null && user.photoPath!.isNotEmpty) {
      if (user.photoPath!.startsWith('http')) {
        return NetworkImage(user.photoPath!);
      }
      if (user.photoPath!.startsWith('assets/')) {
        return AssetImage(user.photoPath!);
      }
    }
    if (user.email.toLowerCase() == 'vp.demo@example.com') {
      return const AssetImage('assets/images/vithuto_avatar.png');
    }
    return const AssetImage('assets/images/assets_img.png');
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        final activeUser = user ?? AuthService.currentUser;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Navy Section matching media_1795644578125_fa27edb4.png
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2F405A),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: topPadding > 0 ? topPadding + 10 : 36,
                    bottom: 24,
                  ),
                  child: Column(
                    children: [
                      // Top Branding Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Left: White Emblem + NBSE CONNECT
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/assets_gon_logo_white.png',
                                  height: 48,
                                  width: 48,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 10),
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'NBSE',
                                      style: TextStyle(
                                        fontFamily: 'Lato',
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                        color: Colors.white,
                                        height: 1.05,
                                      ),
                                    ),
                                    Text(
                                      'CONNECT',
                                      style: TextStyle(
                                        fontFamily: 'Lato',
                                        fontSize: 17,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 1.5,
                                        color: Colors.white,
                                        height: 1.05,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            // Right: Official Color Government Seal
                            Image.asset(
                              'assets/images/assets_gon_logo.png',
                              height: 46,
                              width: 46,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // White Profile Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18000000),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Circular Avatar
                              Container(
                                height: 84,
                                width: 84,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF1E2229),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                    width: 1.5,
                                  ),
                                ),
                                child: ClipOval(
                                  child: Image(
                                    image: _resolveAvatarImage(activeUser),
                                    height: 84,
                                    width: 84,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: const Color(0xFF1E2229),
                                      child: const Center(
                                        child: Icon(Icons.person, color: Colors.white70, size: 40),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              // User Info & Role Badge
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      activeUser.name,
                                      style: const TextStyle(
                                        fontFamily: 'Lato',
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E2229),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.mail_outline,
                                          size: 16,
                                          color: Color(0xFF1E2229),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            activeUser.email,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                              color: Color(0xFF1E2229),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    DashedContainer(
                                      backgroundColor: const Color(0xFFDEEBFC),
                                      color: const Color(0xFF2F405A),
                                      borderRadius: 8.0,
                                      strokeWidth: 1.2,
                                      dashLength: 5.0,
                                      gapLength: 4.0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 14,
                                      ),
                                      child: Center(
                                        child: Text(
                                          activeUser.displayRole,
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF2F405A),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Body Section matching media_1795644578125_fa27edb4.png & media_1795644578126_c1b94d09.png
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // School Name
                      Text(
                        activeUser.school.isNotEmpty
                            ? activeUser.school
                            : 'Viswema Baptist School,\nViswema',
                        style: const TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2229),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // District & State
                      Text(
                        '${activeUser.district}, Nagaland',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF4A5568),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Phone Number with Handset Icon
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 22,
                            color: Color(0xFF1E2229),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            activeUser.phone.isNotEmpty ? activeUser.phone : '9612680384',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E2229),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Divider(color: Color(0xFFE5E7EB), thickness: 1.0),
                      const SizedBox(height: 18),

                      // Section: Experience Details
                      const Text(
                        'Experience Details',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2229),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Row: Experience
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 22,
                            color: Color(0xFF1E2229),
                          ),
                          const SizedBox(width: 12),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                color: Color(0xFF1E2229),
                              ),
                              children: [
                                const TextSpan(text: 'Experience: '),
                                TextSpan(
                                  text: activeUser.experience.isNotEmpty
                                      ? '${activeUser.experience} Years'
                                      : (activeUser.email.toLowerCase() == 'cs.special.demo@example.com'
                                          ? '17 Years'
                                          : (activeUser.email.toLowerCase() == 'cs.demo@example.com'
                                              ? '20 Years'
                                              : (activeUser.email.toLowerCase() == 'headmaster.demo@example.com'
                                                  ? '28 Years'
                                                  : (activeUser.email.toLowerCase() == 'vp.demo@example.com'
                                                      ? '9 Years'
                                                      : '0 Years')))),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row: Qualification
                      Row(
                        children: [
                          const Icon(
                            Icons.school_outlined,
                            size: 22,
                            color: Color(0xFF1E2229),
                          ),
                          const SizedBox(width: 12),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                color: Color(0xFF1E2229),
                              ),
                              children: [
                                const TextSpan(text: 'Qualification: '),
                                TextSpan(
                                  text: activeUser.qualification.isNotEmpty
                                      ? activeUser.qualification
                                      : (activeUser.email.toLowerCase() == 'cs.special.demo@example.com'
                                          ? 'MA B. Ed.'
                                          : (activeUser.email.toLowerCase() == 'cs.demo@example.com'
                                              ? ''
                                              : (activeUser.email.toLowerCase() == 'headmaster.demo@example.com'
                                                  ? 'B.A., B.Ed.'
                                                  : (activeUser.email.toLowerCase() == 'vp.demo@example.com'
                                                      ? 'MBA'
                                                      : '')))),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (activeUser.email.toLowerCase() != 'headmaster.demo@example.com') ...[
                        const SizedBox(height: 22),

                        // Section: Subjects Teaching
                        const Text(
                          'Subjects Teaching',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E2229),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          activeUser.subjectsTeaching.isNotEmpty
                              ? activeUser.subjectsTeaching.map((s) => '• $s').join('\n')
                              : (activeUser.email.toLowerCase() == 'cs.special.demo@example.com'
                                  ? '• Class 12 (History)'
                                  : (activeUser.email.toLowerCase() == 'cs.demo@example.com'
                                      ? '• Class 8 (Mathematics)\n• Class 9 (Science)'
                                      : (activeUser.email.toLowerCase() == 'vp.demo@example.com'
                                          ? '• Pre-Primary to Class 7\n• Class 9 (Book Keeping and Accountancy)\n• Class 10 (Subject not specified)'
                                          : '• No subjects added yet'))),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            color: Color(0xFF1E2229),
                            height: 1.8,
                          ),
                        ),
                      ],
                      const SizedBox(height: 36),

                      // Solid Navy 'Edit Details' Button
                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2F405A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).pushNamed(AppRoutes.addExperience);
                          },
                          child: const Text(
                            'Edit Details',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 180),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const NbseBottomNavBar(
            currentIndex: 0,
          ),
        );
      },
    );
  }
}
