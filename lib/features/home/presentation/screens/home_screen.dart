import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/dashed_container.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../officer/presentation/widgets/nbse_officer_dashboard.dart';

/// Exact Main Dashboard screen matching user uploaded reference media_1795522768545_6b536815.jpg
/// with dynamic role awareness (Teacher, Principal, Center Superintendent, Super Admin, etc.).
class HomeScreen extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final String? userRole;
  final ImageProvider? profileImage;

  const HomeScreen({
    super.key,
    this.userName,
    this.userEmail,
    this.userRole,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        final activeName = userName ?? user?.name ?? 'Solo Martha';
        final activeEmail = userEmail ?? user?.email ?? 'teacher.demo@example.com';
        final activeRole = userRole ?? user?.role ?? 'Teacher';
        final isVerified = user?.isVerified ?? false;
        final isCenterSuperintendentSpecial = activeRole.contains('Center Superintendent');
        final isHeadmaster = activeRole == 'Headmaster';
        final displayRoleText = user?.displayRole ?? (isCenterSuperintendentSpecial ? 'Center Superintendent' : (isHeadmaster ? 'Principal / HM' : activeRole));
        final isLeadership = activeRole.contains('Principal') || activeRole.contains('Headmaster');
        final isVicePrincipal = activeRole.contains('Vice Principal') ||
            activeRole.contains('Assistant HM') ||
            activeRole.contains('Assistant Headmaster');

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F9),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pinned Top Navy Branding Bar (stays fixed while profile card & body scroll underneath)
              Container(
                color: const Color(0xFF2F405A),
                padding: EdgeInsets.only(
                  top: topPadding > 0 ? topPadding + 10 : 36,
                  left: 20,
                  right: 20,
                  bottom: 12,
                ),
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
                          height: 44,
                          width: 44,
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

              // Scrollable Profile Card & Dashboard Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Rounded Navy Underlay + White Profile Card (scrolls under pinned header)
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2F405A),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(28),
                          ),
                        ),
                        padding: const EdgeInsets.only(
                          top: 8,
                          bottom: 24,
                        ),
                        child: Padding(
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
                                    image: _resolveAvatarImage(user, profileImage),
                                    height: 84,
                                    width: 84,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: const Color(0xFF1E2229),
                                      child: Center(
                                        child: Image.asset(
                                          'assets/images/assets_img.png',
                                          height: 42,
                                          width: 42,
                                          fit: BoxFit.contain,
                                        ),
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
                                      activeName,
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
                                            activeEmail,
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
                                      backgroundColor: const Color(0xFFE8F0FE),
                                      color: const Color(0xFF2F405A),
                                      borderRadius: 8.0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 14,
                                      ),
                                      child: Center(
                                        child: Text(
                                          displayRoleText,
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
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
                    ),
                    const SizedBox(height: 24),

                if (!isVerified) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.addExperience);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: DashedContainer(
                        backgroundColor: const Color(0xFFDEEBFC),
                        color: const Color(0xFF2F405A),
                        borderRadius: 10.0,
                        strokeWidth: 1.2,
                        dashLength: 5.0,
                        gapLength: 4.0,
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                        child: const Center(
                          child: Text(
                            'Kindly complete your profile',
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
                    ),
                  ),
                ] else if (activeRole == 'NBSE Officer' ||
                    activeRole == 'Form 6 Assistant' ||
                    activeRole == 'Subject Coordinator' ||
                    activeRole == 'Super Admin') ...[
                  const NbseOfficerDashboard(),
                ] else ...[
                  // Row of 3 Primary Action Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          context: context,
                          iconPath: 'assets/images/assets_profile.png',
                          label: 'View\nProfile',
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.profileView);
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildActionCard(
                          context: context,
                          iconPath: 'assets/images/assets_teamwork.png',
                          label: (isVicePrincipal || isCenterSuperintendentSpecial || isHeadmaster)
                              ? 'View\nColleagues'
                              : (isLeadership ? 'Verify\nTeachers' : 'View\nColleagues'),
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.colleagues);
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildActionCard(
                          context: context,
                          iconPath: 'assets/images/assets_promote.png',
                          label: 'Important\nNotices',
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.notices);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Row 2 of Action Cards for Center Superintendent (Special Case) matching Screenshot 1
                if (isCenterSuperintendentSpecial) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            context: context,
                            iconPath: 'assets/images/assets_exam.png',
                            label: 'Question\nPaper',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Question Paper Module'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(child: SizedBox()),
                        const SizedBox(width: 14),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ),
                ],

                // Row 2 of Action Cards for Vice Principal / Assistant Headmaster & Headmaster
                if (isVicePrincipal || isHeadmaster) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            context: context,
                            iconPath: 'assets/images/assets_exam.png',
                            label: 'Question\nPaper',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Question Paper Module'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildActionCard(
                            context: context,
                            iconPath: 'assets/images/assets_form.png',
                            label: 'Form 6\nSubmit',
                            onTap: () {
                              Navigator.of(context).pushNamed(AppRoutes.form6);
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                ],
                const SizedBox(height: 180),
              ],
            ),
          ),
        ),
      ],
    ),
  );
      },
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required String iconPath,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              iconPath,
              height: 48,
              width: 48,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.folder_shared_outlined,
                size: 44,
                color: Color(0xFF2F405A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E2229),
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider _resolveAvatarImage(UserModel? user, ImageProvider? overrideImage) {
    if (overrideImage != null) return overrideImage;
    if (user?.photoBytes != null) return MemoryImage(user!.photoBytes!);
    if (user?.photoPath != null && user!.photoPath!.isNotEmpty) {
      if (user.photoPath!.startsWith('http')) {
        return NetworkImage(user.photoPath!);
      }
      if (user.photoPath!.startsWith('assets/')) {
        return AssetImage(user.photoPath!);
      }
    }
    if (user?.email.toLowerCase() == 'vp.demo@example.com') {
      return const AssetImage('assets/images/vithuto_avatar.png');
    }
    return const AssetImage('assets/images/assets_img.png');
  }
}
