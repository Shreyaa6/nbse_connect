import 'package:flutter/material.dart';
import '../../features/navigation/presentation/controllers/main_navigation_controller.dart';

/// Floating rounded bottom navigation bar matching official NBSE Connect design.
class NbseBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const NbseBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 72,
        margin: const EdgeInsets.only(left: 18, right: 18, bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 12,
              spreadRadius: 0,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(
              context: context,
              index: 0,
              label: 'Home',
              icon: Image.asset(
                'assets/images/assets_dashboard_white.png',
                height: 24,
                width: 24,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.grid_view_rounded,
                  size: 24,
                  color: Colors.white,
                ),
              ),
              inactiveWidget: Image.asset(
                'assets/images/assets_dashboard_blue.png',
                height: 24,
                width: 24,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.grid_view_rounded,
                  size: 24,
                  color: Color(0xFF1E2229),
                ),
              ),
            ),
            _buildNavItem(
              context: context,
              index: 1,
              label: 'Events',
              icon: Image.asset(
                'assets/images/assets_calender.png',
                height: 22,
                width: 22,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.calendar_month_outlined,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              inactiveWidget: Image.asset(
                'assets/images/assets_calender.png',
                height: 24,
                width: 24,
                color: const Color(0xFF1E2229),
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.calendar_month_outlined,
                  size: 24,
                  color: Color(0xFF1E2229),
                ),
              ),
            ),
            _buildNavItem(
              context: context,
              index: 2,
              label: 'Circulars',
              icon: Image.asset(
                'assets/images/assets_circular_white.png',
                height: 22,
                width: 22,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.description_outlined,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              inactiveWidget: Image.asset(
                'assets/images/assets_circular.png',
                height: 24,
                width: 24,
                color: const Color(0xFF1E2229),
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.description_outlined,
                  size: 24,
                  color: Color(0xFF1E2229),
                ),
              ),
            ),
            _buildNavItem(
              context: context,
              index: 3,
              label: 'Settings',
              icon: Image.asset(
                'assets/images/assets_user_white.png',
                height: 24,
                width: 24,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.person_outline,
                  size: 24,
                  color: Colors.white,
                ),
              ),
              inactiveWidget: Image.asset(
                'assets/images/assets_user_blue.png',
                height: 24,
                width: 24,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.person_outline,
                  size: 24,
                  color: Color(0xFF1E2229),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required String label,
    required Widget icon,
    required Widget inactiveWidget,
  }) {
    final isSelected = currentIndex == index;

    if (isSelected) {
      return Container(
        height: 52,
        width: 52,
        decoration: const BoxDecoration(
          color: Color(0xFF2F405A),
          shape: BoxShape.circle,
        ),
        child: Center(child: icon),
      );
    }

    return InkWell(
      onTap: () {
        if (onTap != null) {
          onTap!(index);
        } else {
          MainNavigationController.switchTab(context, index);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            inactiveWidget,
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E2229),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
