import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';

/// Central controller managing tab selection and subpage back-navigation
/// for the floating bottom navigation bar.
class MainNavigationController {
  MainNavigationController._();

  /// Holds the currently active tab index (0: Home, 1: Events, 2: Circulars, 3: Settings).
  static final ValueNotifier<int> currentTabNotifier = ValueNotifier<int>(0);

  /// Switches to [targetIndex] seamlessly across the entire app.
  /// If subpages (such as Edit Profile or Helpdesk) are open, it safely pops them
  /// until reaching MainNavigationScreen without resetting browser history.
  static void switchTab(BuildContext context, int targetIndex) {
    currentTabNotifier.value = targetIndex;
    final navigator = Navigator.of(context);

    // If subroutes are pushed on top of MainNav, pop back to MainNav
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.settings.name == AppRoutes.mainNav || route.isFirst);
    } else {
      // If opened as a fresh standalone entry point, replace with MainNav
      navigator.pushReplacementNamed(
        AppRoutes.mainNav,
        arguments: targetIndex,
      );
    }
  }
}
