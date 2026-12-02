import 'package:flutter/material.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/colleagues/presentation/screens/colleagues_screen.dart';
import '../../features/events/data/models/event_item.dart';
import '../../features/events/presentation/screens/create_event_screen.dart';
import '../../features/events/presentation/screens/event_details_screen.dart';
import '../../features/form6/presentation/screens/form6_menu_screen.dart';
import '../../features/form6/presentation/screens/form6a_screen.dart';
import '../../features/form6/presentation/screens/form6b_screen.dart';
import '../../features/form6/presentation/screens/form6c_screen.dart';
import '../../features/form6/presentation/screens/form6d_screen.dart';
import '../../features/helpdesk/presentation/screens/helpdesk_screen.dart';
import '../../features/intro/presentation/screens/intro_screen.dart';
import '../../features/navigation/presentation/screens/main_navigation_screen.dart';
import '../../features/notices/presentation/screens/notices_screen.dart';
import '../../features/officer/presentation/screens/consignment_tracking_screen.dart';
import '../../features/settings/presentation/screens/edit_profile_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/teacher_profile/presentation/screens/add_experience_screen.dart';
import '../../features/teacher_profile/presentation/screens/profile_view_screen.dart';
import 'app_routes.dart';

/// Centralized route generator connecting all app screens.
class RouteGenerator {
  RouteGenerator._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(settings: settings, builder: (_) => const SplashScreen());
      case AppRoutes.intro:
        return MaterialPageRoute(settings: settings, builder: (_) => const IntroScreen());
      case AppRoutes.login:
        return MaterialPageRoute(settings: settings, builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(settings: settings, builder: (_) => const RegisterScreen());
      case AppRoutes.addExperience:
        return MaterialPageRoute(settings: settings, builder: (_) => const AddExperienceScreen());
      case AppRoutes.mainNav:
        final initialIndex = settings.arguments as int? ?? 0;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MainNavigationScreen(initialIndex: initialIndex),
        );
      case AppRoutes.profileView:
        return MaterialPageRoute(settings: settings, builder: (_) => const ProfileViewScreen());
      case AppRoutes.colleagues:
        return MaterialPageRoute(settings: settings, builder: (_) => const ColleaguesScreen());
      case AppRoutes.circulars:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainNavigationScreen(initialIndex: 2),
        );
      case AppRoutes.events:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainNavigationScreen(initialIndex: 1),
        );
      case AppRoutes.createEvent:
        return MaterialPageRoute(settings: settings, builder: (_) => const CreateEventScreen());
      case AppRoutes.editProfile:
        return MaterialPageRoute(settings: settings, builder: (_) => const EditProfileScreen());
      case AppRoutes.helpdesk:
        return MaterialPageRoute(settings: settings, builder: (_) => const HelpdeskScreen());
      case AppRoutes.eventDetails:
        final event = settings.arguments as EventItem?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => event != null
              ? EventDetailsScreen(
                  title: event.title,
                  conductedDate: event.date,
                  activity: event.activity,
                  eventDate: event.date,
                  location: event.location,
                  maleParticipants: event.maleParticipants,
                  femaleParticipants: event.femaleParticipants,
                  createdBy: event.createdBy,
                  imagePath: event.imagePath ?? 'assets/images/event_classroom.jpg',
                )
              : const EventDetailsScreen(),
        );
      case AppRoutes.notices:
        return MaterialPageRoute(settings: settings, builder: (_) => const NoticesScreen());
      case AppRoutes.form6:
        return MaterialPageRoute(settings: settings, builder: (_) => const Form6MenuScreen());
      case AppRoutes.form6A:
        return MaterialPageRoute(settings: settings, builder: (_) => const Form6AScreen());
      case AppRoutes.form6B:
        return MaterialPageRoute(settings: settings, builder: (_) => const Form6BScreen());
      case AppRoutes.form6C:
        return MaterialPageRoute(settings: settings, builder: (_) => const Form6CScreen());
      case AppRoutes.form6CHigherSecondary:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const Form6CScreen(isHigherSecondary: true),
        );
      case AppRoutes.form6D:
        return MaterialPageRoute(settings: settings, builder: (_) => const Form6DScreen());
      case AppRoutes.consignmentTracking:
        return MaterialPageRoute(settings: settings, builder: (_) => const ConsignmentTrackingScreen());
      default:
        return _errorRoute(settings.name);
    }
  }

  static Route<dynamic> _errorRoute(String? routeName) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(
          child: Text('No route defined for "$routeName"'),
        ),
      ),
    );
  }
}
