import 'package:flutter/material.dart';
import '../../../../core/widgets/nbse_bottom_nav_bar.dart';
import '../../../circulars/presentation/screens/circulars_screen.dart';
import '../../../events/presentation/screens/events_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../controllers/main_navigation_controller.dart';

export '../controllers/main_navigation_controller.dart';

/// Floating rounded bottom navigation bar matching media_1795522768545_6b536815.jpg.
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    HomeScreen(),
    EventsScreen(),
    CircularsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    MainNavigationController.currentTabNotifier.value = widget.initialIndex;
    MainNavigationController.currentTabNotifier.addListener(_onTabChange);
  }

  @override
  void didUpdateWidget(covariant MainNavigationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      _currentIndex = widget.initialIndex;
      MainNavigationController.currentTabNotifier.value = widget.initialIndex;
    }
  }

  @override
  void dispose() {
    MainNavigationController.currentTabNotifier.removeListener(_onTabChange);
    super.dispose();
  }

  void _onTabChange() {
    if (mounted && _currentIndex != MainNavigationController.currentTabNotifier.value) {
      setState(() {
        _currentIndex = MainNavigationController.currentTabNotifier.value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NbseBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          MainNavigationController.switchTab(context, index);
        },
      ),
    );
  }
}
