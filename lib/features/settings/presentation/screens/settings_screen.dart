import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/dashed_container.dart';
import '../../../../core/widgets/nbse_app_bar.dart';
import '../../../auth/data/models/user_model.dart';

/// Screen allowing users to manage settings matching media_1795525883522_bba24ced.jpg
/// dynamically bound to the authenticated user session.
class SettingsScreen extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final String? userRole;
  final ImageProvider? profileImage;

  const SettingsScreen({
    super.key,
    this.userName,
    this.userEmail,
    this.userRole,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        final activeName = userName ?? user?.name ?? 'Solo Martha';
        final activeEmail = userEmail ?? user?.email ?? 'teacher.demo@example.com';
        final activeRole = userRole ?? user?.displayRole ?? 'Teacher';

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F9),
          appBar: const NbseAppBar(),
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              children: [
                // White Profile Card matching media_1795525883522_bba24ced.jpg
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C000000),
                        blurRadius: 10,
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
                          child: profileImage != null
                              ? Image(
                                  image: profileImage!,
                                  height: 84,
                                  width: 84,
                                  fit: BoxFit.cover,
                                )
                              : (user?.photoBytes != null
                                  ? Image.memory(
                                      user!.photoBytes!,
                                      height: 84,
                                      width: 84,
                                      fit: BoxFit.cover,
                                    )
                                  : (user?.photoPath != null && user!.photoPath!.startsWith('http')
                                      ? Image.network(
                                          user.photoPath!,
                                          height: 84,
                                          width: 84,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            color: const Color(0xFF1E2229),
                                            child: const Center(
                                              child: Icon(Icons.person, color: Colors.white70, size: 40),
                                            ),
                                          ),
                                        )
                                      : Image.asset(
                                          user?.photoPath ?? (user?.email.toLowerCase() == 'vp.demo@example.com' ? 'assets/images/vithuto_avatar.png' : 'assets/images/assets_img.png'),
                                          height: 84,
                                          width: 84,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            color: const Color(0xFF1E2229),
                                            child: const Center(
                                              child: Icon(Icons.person, color: Colors.white70, size: 40),
                                            ),
                                          ),
                                        ))),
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
                                  activeRole,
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
                const SizedBox(height: 20),
                // Menu Items Card with 4 Options
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Column(
                      children: [
                        _buildMenuItem(
                          context: context,
                          icon: Icons.person_outline,
                          title: 'Edit Profile',
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.editProfile);
                          },
                        ),
                        const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                        _buildMenuItem(
                          context: context,
                          icon: Icons.help_outline_rounded,
                          title: 'Helpdesk / Support',
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.helpdesk);
                          },
                        ),
                        const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                        _buildMenuItem(
                          context: context,
                          icon: Icons.share_outlined,
                          title: 'Share the app',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sharing NBSE Connect application link...'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                        _buildMenuItem(
                          context: context,
                          icon: Icons.logout_rounded,
                          title: 'Logout',
                          onTap: () {
                            _showLogoutDialog(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 180),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Row(
          children: [
            // Icon container with light blue background
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFDEEBFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 24,
                  color: const Color(0xFF2F405A),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Menu title
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2229),
                ),
              ),
            ),
            // Chevron arrow
            const Icon(
              Icons.chevron_right,
              size: 24,
              color: Color(0xFF2F405A),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Logout',
          style: TextStyle(
            fontFamily: 'Lato',
            fontWeight: FontWeight.bold,
            color: Color(0xFF2F405A),
          ),
        ),
        content: const Text(
          'Are you sure you want to log out of NBSE Connect?',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2F405A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              AuthService.logout();
              Navigator.of(ctx).pop();
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.login,
                (route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
