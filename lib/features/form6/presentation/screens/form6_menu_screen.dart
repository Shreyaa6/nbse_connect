import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../navigation/presentation/controllers/main_navigation_controller.dart';

/// Form 6 Main Menu screen matching Screenshot 1 & 3.
class Form6MenuScreen extends StatelessWidget {
  const Form6MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    final categories = [
      {
        'code': '6A',
        'title': 'Teaching Staff',
        'subtitle': 'Pre-Primary to Class 10',
        'route': AppRoutes.form6A,
      },
      {
        'code': '6B',
        'title': 'Non-Teaching Staff',
        'subtitle': 'Including Fourth Grade Staff',
        'route': AppRoutes.form6B,
      },
      {
        'code': '6C',
        'title': 'Students (Upto Class X)',
        'subtitle': 'Pre-Primary to Class 10',
        'route': AppRoutes.form6C,
      },
      {
        'code': '6C',
        'title': 'Students (Class XI & XII)',
        'subtitle': 'Class 11 & Class 12',
        'route': AppRoutes.form6CHigherSecondary,
      },
      {
        'code': '6D',
        'title': 'Teaching Staff',
        'subtitle': 'Class 11 & 12',
        'route': AppRoutes.form6D,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Navy Header (Branding + Title)
          Container(
            color: const Color(0xFF2F405A),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: topPadding > 0 ? topPadding + 10 : 36,
                    left: 20,
                    right: 20,
                    bottom: 22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Branding Bar (Logo + Seal)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/assets_gon_logo_white.png',
                                height: 44,
                                width: 44,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.school_outlined,
                                  size: 38,
                                  color: Colors.white,
                                ),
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
                          ClipOval(
                            child: Image.asset(
                              'assets/images/assets_gon_logo.png',
                              height: 44,
                              width: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // "Form 6" Title
                      const Text(
                        'Form 6',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // School subtitle
                      Text(
                        AuthService.currentUser.schoolWithCode,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                // Smooth rounded top transition into white
                Container(
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF4F5F9),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                ),
              ],
            ),
          ),

          // Category Cards List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 180),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06000000),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () {
                      final route = cat['route'];
                      if (route != null) {
                        Navigator.of(context).pushNamed(route);
                      } else {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${cat['code']} - ${cat['title']} is under review'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                      child: Row(
                        children: [
                          // Teal Badge (e.g. 6A, 6B)
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFF14B8A6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                cat['code'] as String,
                                style: const TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Title & Subtitle
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat['title'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Lato',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F2942),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  cat['subtitle'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Trailing Double Arrow
                          const Icon(
                            Icons.keyboard_double_arrow_right_rounded,
                            color: Color(0xFF2F405A),
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
