import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nbse_connect/core/routes/route_generator.dart';
import 'package:nbse_connect/core/services/auth_service.dart';
import 'package:nbse_connect/features/auth/presentation/screens/login_screen.dart';
import 'package:nbse_connect/features/circulars/presentation/screens/circulars_screen.dart';
import 'package:nbse_connect/features/colleagues/presentation/screens/colleagues_screen.dart';
import 'package:nbse_connect/features/events/presentation/screens/events_screen.dart';
import 'package:nbse_connect/features/form6/presentation/screens/form6_menu_screen.dart';
import 'package:nbse_connect/features/form6/presentation/screens/form6a_screen.dart';
import 'package:nbse_connect/features/form6/presentation/screens/form6b_screen.dart';
import 'package:nbse_connect/features/form6/presentation/screens/form6c_screen.dart';
import 'package:nbse_connect/features/form6/presentation/screens/form6d_screen.dart';
import 'package:nbse_connect/features/helpdesk/presentation/screens/helpdesk_screen.dart';
import 'package:nbse_connect/features/home/presentation/screens/home_screen.dart';
import 'package:nbse_connect/features/intro/presentation/screens/intro_screen.dart';
import 'package:nbse_connect/features/navigation/presentation/screens/main_navigation_screen.dart';
import 'package:nbse_connect/features/notices/presentation/screens/notices_screen.dart';
import 'package:nbse_connect/features/settings/presentation/screens/edit_profile_screen.dart';
import 'package:nbse_connect/features/settings/presentation/screens/settings_screen.dart';
import 'package:nbse_connect/features/splash/presentation/screens/splash_screen.dart';

void main() {
  setUp(() {
    AuthService.currentUserNotifier.value = AuthService.mockAccounts
        .firstWhere((acc) => acc.email == 'teacher.demo@example.com')
        .toUserModel();
  });

  testWidgets('SplashScreen renders image and transitions to IntroScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: SplashScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.byType(Image), findsWidgets);
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pumpAndSettle();
    expect(find.text('Form Submissions'), findsOneWidget);
  });

  testWidgets('IntroScreen renders animation slides and navigates to Login', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: IntroScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Form Submissions'), findsOneWidget);
    expect(find.text('Submit Form 6 (ABC) & Question Paper Tracking with ease'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Tap Next
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Teachers Profiling'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('CircularsScreen renders circular cards, search, and empty state', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: CircularsScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Circulars'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.textContaining('Maths Olympiad'), findsOneWidget);
    expect(find.textContaining('Career Sensitivity'), findsOneWidget);

    // Enter search that returns no results (like in user screenshot 'Aust')
    await tester.enterText(find.byType(TextField), 'Aust');
    await tester.pump();
    expect(find.textContaining('Maths Olympiad'), findsNothing);
    expect(find.byType(Image), findsWidgets); // Empty state illustration

    // Clear search
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.textContaining('Maths Olympiad'), findsOneWidget);

    // Tap on Maths Olympiad card to open link
    await tester.tap(find.textContaining('Maths Olympiad'));
    await tester.pump();

    // Tap share button
    await tester.tap(find.byIcon(Icons.share).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Circular link copied'), findsOneWidget);
  });

  testWidgets('EventsScreen renders heading, search button, date filter and event card', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: EventsScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('Between 22nd November, 2026 - 28th November, 2026'), findsOneWidget);
    expect(find.text('Listening And Speaking Test Class 12\nArts'), findsOneWidget);

    // Tap Filter button to open Search Filters dialog
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Search Filters'), findsOneWidget);
    expect(find.text('Search by Words / Title'), findsOneWidget);
    expect(find.text('Starting Date of Program'), findsOneWidget);
    expect(find.text('Ending Date of Program'), findsOneWidget);
    expect(find.text('District'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);

    // Tap District field to open dropdown matching screenshot
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();
    expect(find.text('Select District'), findsOneWidget);
    expect(find.text('Dimapur').last, findsOneWidget);

    // Select Dimapur
    await tester.tap(find.text('Dimapur').last);
    await tester.pumpAndSettle();

    // Tap Reset
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Search Filters'), findsNothing);

    // Tap event card to navigate to EventDetailsScreen
    await tester.tap(find.text('Listening And Speaking Test Class 12\nArts'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Listening And Speaking Test Class 12'), findsOneWidget);
    expect(find.text('Event Details'), findsOneWidget);
    // Verify back and share overlay buttons are removed matching screenshot
    expect(find.byIcon(Icons.share_outlined), findsNothing);
    expect(find.textContaining('Extracurricular'), findsOneWidget);
    expect(find.textContaining('Location:'), findsOneWidget);
    expect(find.textContaining('Male Participants:'), findsOneWidget);
    expect(find.textContaining('Female Participants:'), findsOneWidget);
    expect(find.textContaining('Keheizuyile Herie'), findsOneWidget);
  });

  testWidgets('EventsScreen navigates to CreateEventScreen and submits new event', (WidgetTester tester) async {
    AuthService.login('vp.demo@example.com', 'demo1234');
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: EventsScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));

    expect(find.text('Create Event'), findsOneWidget);
    await tester.tap(find.text('Create Event'));
    await tester.pumpAndSettle();

    expect(find.text('Create Event'), findsWidgets);
    expect(find.text('Please make sure all the required fields are properly filled.'), findsOneWidget);
    expect(find.text('Event Name'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Starting Date'), findsOneWidget);
    expect(find.text('Ending Date'), findsOneWidget);
    expect(find.text('Activities'), findsOneWidget);
    expect(find.text('Venue / Place'), findsOneWidget);
    expect(find.text('District'), findsOneWidget);
    expect(find.text('Male Participants'), findsOneWidget);
    expect(find.text('Female Participants'), findsOneWidget);

    // Fill event name and venue
    await tester.enterText(find.widgetWithText(TextFormField, 'Enter Event Name'), 'Annual Science Exhibition');
    await tester.enterText(find.widgetWithText(TextFormField, 'Enter Venue / Place'), 'Science Block');

    // Tap Submit
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit'));
    await tester.pumpAndSettle();

    // Verify popped back and new event appears
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Annual Science Exhibition'), findsOneWidget);
  });

  testWidgets('SettingsScreen renders profile card and all 4 menu options', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: SettingsScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Solo Martha'), findsOneWidget);
    expect(find.text('teacher.demo@example.com'), findsOneWidget);
    expect(find.text('Teacher'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Helpdesk / Support'), findsOneWidget);
    expect(find.text('Share the app'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('EditProfileScreen renders fields, gender toggle, and save button', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: EditProfileScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Solo Martha'), findsOneWidget);
    expect(find.text('+91 9862000001'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);

    // Tap on the circular avatar image to open image source picker
    final avatarFinder = find.byType(Stack).first;
    await tester.tap(avatarFinder);
    await tester.pumpAndSettle();
    expect(find.text('Select Image Source'), findsOneWidget);
    expect(find.text('Choose from Gallery'), findsOneWidget);
    expect(find.text('Take Photo with Camera'), findsOneWidget);

    // Dismiss modal sheet
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Select Image Source'), findsNothing);

    // Tap Male toggle
    await tester.tap(find.text('Male'));
    await tester.pump();

    // Tap Save button
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
  });

  testWidgets('HelpdeskScreen toggles feedback and transitions to submitted state', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: HelpdeskScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Helpdesk'), findsOneWidget);
    expect(
      find.text('Please mention your query here and our team will get back within 48 working hours.'),
      findsOneWidget,
    );
    expect(find.text('Feedback'), findsOneWidget);
    expect(find.text('Suggestion'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);

    // Enter message
    await tester.enterText(find.widgetWithText(TextFormField, ''), 'Testing Helpdesk issue resolution');
    await tester.pump();

    // Tap Submit
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pump();

    // Verify submitted state
    expect(find.text('Helpdesk Query Submitted'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
  });

  testWidgets('MainNavigationScreen switches tabs properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Solo Martha'), findsOneWidget);

    // Tap Events tab
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Events'), findsWidgets);

    // Tap Circulars tab
    await tester.tap(find.text('Circulars'));
    await tester.pumpAndSettle();
    expect(find.text('Circulars'), findsWidgets);

    // Tap Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);

    // Tap Home tab
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('View\nProfile'), findsOneWidget);
  });

  testWidgets('Settings -> Edit Profile -> Tap Circulars navigates seamlessly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(initialIndex: 3),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Edit Profile'), findsOneWidget);

    // Tap Edit Profile
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);

    // Tap Circulars in bottom navigation bar while on Edit Profile
    await tester.tap(find.text('Circulars'));
    await tester.pumpAndSettle();

    // Verify Circulars is displayed!
    expect(find.text('Circulars'), findsOneWidget);
  });

  testWidgets('Settings -> Helpdesk -> Tap Home navigates seamlessly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(initialIndex: 3),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Helpdesk / Support'), findsOneWidget);

    // Tap Helpdesk
    await tester.tap(find.text('Helpdesk / Support'));
    await tester.pumpAndSettle();
    expect(find.text('Submit'), findsOneWidget);

    // Tap Home in the bottom nav bar while on Helpdesk
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    // Verify Home is displayed!
    expect(find.text('View\nProfile'), findsOneWidget);
  });

  testWidgets('Home -> Tap Important Notices opens NoticesScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(initialIndex: 0),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    expect(find.text('Important\nNotices'), findsOneWidget);

    // Tap Important Notices
    await tester.tap(find.text('Important\nNotices'));
    await tester.pumpAndSettle();

    // Verify View Notices screen is displayed (Teachers see only their own notices without Colleagues tab)
    expect(find.text('View Notices'), findsOneWidget);
    expect(find.text('Self'), findsNothing);
    expect(find.text('Colleagues'), findsNothing);
  });

  // Role-Based Authentication & Toggle Login Tests
  test('AuthService validates all 11 user credentials and roles correctly', () {
    final credentials = [
      {'role': 'Teacher', 'email': 'teacher.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Vice Principal / Assistant HM', 'email': 'vp.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Center Superintendent', 'email': 'cs.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Center Superintendent (Special Case)', 'email': 'cs.special.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Form 6 Assistant', 'email': 'f6assistant.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Headmaster', 'email': 'headmaster.demo@example.com', 'pass': 'demo1234'},
      {'role': 'NBSE Officer', 'email': 'officer.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Subject Coordinator', 'email': 'coord.bw.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Principal', 'email': 'principal.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Subject Coordinator', 'email': 'coord.maths.demo@example.com', 'pass': 'demo1234'},
      {'role': 'Super Admin', 'email': 'admin.demo@example.com', 'pass': 'demo1234'},
    ];

    for (final cred in credentials) {
      final error = AuthService.login(cred['email']!, cred['pass']!);
      expect(error, isNull, reason: 'Failed for ${cred['role']} with email ${cred['email']}');
      expect(AuthService.currentUser.role, cred['role']);
      expect(AuthService.currentUser.email.toLowerCase(), cred['email']!.toLowerCase());
    }
  });

  test('AuthService returns errors for invalid credentials', () {
    expect(AuthService.login('', ''), 'Please enter your Email ID');
    expect(AuthService.login('admin.demo@example.com', ''), 'Please enter your Password');
    expect(AuthService.login('admin.demo@example.com', 'wrongpass'), 'Incorrect password. Please verify your password.');
    expect(AuthService.login('unknown@user.com', 'pass123'), contains('Invalid credentials'));
  });

  testWidgets('LoginScreen allows logging in as Principal and updates Home role', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));

    expect(find.text('Login'), findsOneWidget);

    // Enter Principal credentials
    await tester.enterText(find.byType(TextFormField).first, 'principal.demo@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'demo1234');
    await tester.pump();

    // Tap Log In
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    // Should navigate to Home with Principal role (unverified -> Kindly complete your profile)
    expect(find.text('Mughato Zhimo'), findsOneWidget);
    expect(find.text('Principal'), findsWidgets);
    expect(find.text('principal.demo@example.com'), findsOneWidget);
    expect(find.text('Kindly complete your profile'), findsOneWidget);

    // Events tab shows under verification
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Your account is under verification'), findsOneWidget);

    // Circulars tab shows under verification
    await tester.tap(find.text('Circulars'));
    await tester.pumpAndSettle();
    expect(find.text('Your account is under verification'), findsOneWidget);
  });

  testWidgets('LoginScreen allows logging in as Center Superintendent (GHSS Bhandari)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));

    // Enter Center Superintendent credentials
    await tester.enterText(find.byType(TextFormField).first, 'cs.demo@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'demo1234');
    await tester.pump();

    // Tap Log In
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    // Should navigate to Home with L TIAMEREN LONGKUMER and 4-card layout
    expect(find.text('L TIAMEREN LONGKUMER'), findsOneWidget);
    expect(find.text('Center Superintendent'), findsWidgets);
    expect(find.text('cs.demo@example.com'), findsOneWidget);
    expect(find.text('View\nProfile'), findsOneWidget);
    expect(find.text('View\nColleagues'), findsOneWidget);
    expect(find.text('Important\nNotices'), findsOneWidget);
    expect(find.text('Question\nPaper'), findsOneWidget);
  });

  testWidgets('Vice Principal / Assistant Headmaster login renders 5 action cards and full profile details', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));

    // Log in as Vithuto Rhetso
    await tester.enterText(find.byType(TextFormField).first, 'vp.demo@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'demo1234');
    await tester.pump();
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    // Verify Home screen for Vice Principal / Assistant HM
    expect(find.text('Vithuto Rhetso'), findsOneWidget);
    expect(find.text('vp.demo@example.com'), findsOneWidget);
    expect(find.text('Vice Principal / Assistant HM'), findsOneWidget);
    expect(find.text('View\nProfile'), findsOneWidget);
    expect(find.text('View\nColleagues'), findsOneWidget);
    expect(find.text('Important\nNotices'), findsOneWidget);
    expect(find.text('Question\nPaper'), findsOneWidget);
    expect(find.text('Form 6\nSubmit'), findsOneWidget);

    // Tap View Profile
    await tester.tap(find.text('View\nProfile'));
    await tester.pumpAndSettle();

    // Verify ProfileViewScreen
    expect(find.textContaining('Viswema Baptist School'), findsOneWidget);
    expect(find.text('Kohima, Nagaland'), findsOneWidget);
    expect(find.text('9612680384'), findsOneWidget);
    expect(find.text('Experience Details'), findsOneWidget);
    expect(find.text('Subjects Teaching'), findsOneWidget);
    expect(find.text('Edit Details'), findsOneWidget);

    // Tap Edit Details -> AddExperienceScreen
    await tester.tap(find.text('Edit Details'));
    await tester.pumpAndSettle();

    // Verify AddExperienceScreen
    expect(find.text('Add Experience'), findsOneWidget);
    expect(find.text('District *'), findsOneWidget);
    expect(find.text('School (Currently Employed In) *'), findsOneWidget);
    expect(find.text('Kohima'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });

  testWidgets('ColleaguesScreen renders View Staffs, expandable cards, and actions', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AuthService.login('vp.demo@example.com', 'demo1234');

    await tester.pumpWidget(const MaterialApp(
      home: ColleaguesScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    // Verify Header
    expect(find.text('View Staffs'), findsOneWidget);
    expect(find.text('2604 - Viswema Baptist School, Viswema'), findsOneWidget);
    expect(find.text('Find your colleagues'), findsOneWidget);

    // Verify staff cards in list
    expect(find.text('Vithuto Rhetso'), findsOneWidget);
    expect(find.text('Vitonu Neikha'), findsOneWidget);
    expect(find.text('Vingore Neikha'), findsOneWidget);

    // Tap Vithuto Rhetso to expand
    await tester.tap(find.text('Vithuto Rhetso'));
    await tester.pumpAndSettle();

    // Verify expanded details
    expect(find.textContaining('Experience: '), findsOneWidget);
    expect(find.text('9 Years'), findsWidgets);
    expect(find.textContaining('Qualification: '), findsOneWidget);
    expect(find.text('MBA'), findsOneWidget);
    expect(find.text('Subjects Teaching'), findsOneWidget);
    expect(find.text('• Pre-Primary to Class 7'), findsOneWidget);
    expect(find.text('• Class 9 (Book Keeping and Accountancy)'), findsOneWidget);

    // Since Vithuto Rhetso is the logged-in user, no Deactivate button on his card
    expect(find.text('Deactivate'), findsNothing);

    // Tap Vitonu Neikha to expand
    await tester.tap(find.text('Vitonu Neikha'));
    await tester.pumpAndSettle();

    expect(find.text('M.Sc with B.Ed'), findsOneWidget);
    expect(find.text('• Class 8 (Science)'), findsOneWidget);
    expect(find.text('Deactivate'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    final deactivateFinder = find.widgetWithText(OutlinedButton, 'Deactivate');
    await tester.tap(deactivateFinder);
    await tester.pumpAndSettle();

    // Should now show Verify button for Vitonu
    expect(find.text('Verify'), findsOneWidget);
    expect(find.text('Vitonu Neikha deactivated'), findsOneWidget);

    // Tap Verify
    final verifyFinder = find.widgetWithText(OutlinedButton, 'Verify');
    await tester.tap(verifyFinder);
    await tester.pumpAndSettle();

    // Should toggle back to Deactivate
    expect(find.text('Deactivate'), findsOneWidget);
    expect(find.text('Vitonu Neikha verified successfully'), findsOneWidget);

    // Tap Remove
    final removeFinder = find.widgetWithText(OutlinedButton, 'Remove');
    await tester.tap(removeFinder);
    await tester.pumpAndSettle();

    // Vitonu should be removed and Undo available
    expect(find.text('Vitonu Neikha removed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    // Tap Undo
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Vitonu Neikha'), findsOneWidget);
  });

  testWidgets('NoticesScreen renders View Notices, Self empty state, Colleagues notices, and file redirection', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AuthService.login('vp.demo@example.com', 'demo1234');

    await tester.pumpWidget(const MaterialApp(
      home: NoticesScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    // Verify Title and Greeting
    expect(find.text('Hey vithuto rhetso 👋'), findsOneWidget);
    expect(find.text('View Notices'), findsOneWidget);
    expect(find.text('Self'), findsOneWidget);
    expect(find.text('Colleagues'), findsOneWidget);

    // Initial Self tab is active, showing empty state
    expect(find.byType(Image), findsWidgets);

    // Switch to Colleagues tab
    await tester.tap(find.text('Colleagues'));
    await tester.pumpAndSettle();

    // Verify Colleague Notice card details
    expect(find.text('Vitonu Neikha'), findsOneWidget);
    expect(find.textContaining('Please report for evaluation duty'), findsWidgets);
    expect(find.text('3rd February, 2026'), findsWidgets);
    expect(find.textContaining('Subject: '), findsWidgets);
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('View File'), findsWidgets);

    // Toggle Accepted
    await tester.tap(find.text('Accepted').first);
    await tester.pumpAndSettle();
    expect(find.text('Accept'), findsOneWidget);

    // Search filter test
    await tester.enterText(find.byType(TextField), 'Science');
    await tester.pumpAndSettle();
    expect(find.text('Vitonu Neikha'), findsOneWidget);
  });

  testWidgets('HomeScreen navigates to Form6MenuScreen for Vice Principal', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AuthService.login('vp.demo@example.com', 'demo1234');

    await tester.pumpWidget(const MaterialApp(
      home: HomeScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Form 6\nSubmit'), findsOneWidget);
    await tester.tap(find.text('Form 6\nSubmit'));
    await tester.pumpAndSettle();

    expect(find.text('Form 6'), findsOneWidget);
    expect(find.text('2604 - Viswema Baptist School, Viswema'), findsOneWidget);
    expect(find.text('6A'), findsOneWidget);
  });

  testWidgets('Form6MenuScreen renders 5 options and opens Form6AScreen on tap of 6A', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AuthService.loginAs(AuthService.mockAccounts[1]);
    await tester.pumpWidget(const MaterialApp(
      home: Form6MenuScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Form 6'), findsOneWidget);
    expect(find.text('2604 - Viswema Baptist School, Viswema'), findsOneWidget);
    expect(find.text('6A'), findsOneWidget);
    expect(find.text('Teaching Staff'), findsNWidgets(2));
    expect(find.text('6B'), findsOneWidget);
    expect(find.text('Non-Teaching Staff'), findsOneWidget);
    expect(find.text('Students (Upto Class X)'), findsOneWidget);
    expect(find.text('Students (Class XI & XII)'), findsOneWidget);
    expect(find.text('6D'), findsOneWidget);

    // Tap 6D to navigate to Form6DScreen
    await tester.tap(find.text('6D'));
    await tester.pumpAndSettle();
    expect(find.text('Form 6D'), findsOneWidget);
    expect(find.text('Form 6D will only list faculties who are teaching in Class 11 and 12'), findsOneWidget);

    // Pop back to menu
    Navigator.of(tester.element(find.text('Form 6D'))).pop();
    await tester.pumpAndSettle();

    // Tap 6B to navigate to Form6BScreen
    await tester.tap(find.text('6B'));
    await tester.pumpAndSettle();
    expect(find.text('Form 6B'), findsOneWidget);
    expect(find.text('Non-Teaching Staff'), findsOneWidget);

    // Pop back to menu
    Navigator.of(tester.element(find.text('Form 6B'))).pop();
    await tester.pumpAndSettle();

    // Tap Students (Upto Class X) to navigate to Form6CScreen
    await tester.tap(find.text('Students (Upto Class X)'));
    await tester.pumpAndSettle();
    expect(find.text('Form 6C'), findsOneWidget);
    expect(find.text('Pre-Primary'), findsOneWidget);

    // Pop back to menu
    Navigator.of(tester.element(find.text('Form 6C'))).pop();
    await tester.pumpAndSettle();

    // Tap Students (Class XI & XII) to navigate to Higher Secondary Form6CScreen
    await tester.tap(find.text('Students (Class XI & XII)'));
    await tester.pumpAndSettle();
    expect(find.text('Form 6C'), findsOneWidget);
    expect(find.text('Class 11 (Arts)'), findsOneWidget);
    expect(find.text('Class 12 (Arts)'), findsOneWidget);

    // Pop back to menu
    Navigator.of(tester.element(find.text('Form 6C'))).pop();
    await tester.pumpAndSettle();

    // Tap 6A to navigate to Form6AScreen
    await tester.tap(find.text('6A'));
    await tester.pumpAndSettle();
    expect(find.text('Form 6A'), findsOneWidget);
    expect(find.text('Teaching Faculties'), findsOneWidget);
  });

  testWidgets('Form6AScreen handles faculties expand, verify/deactivate, remove/undo, and submit flow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AuthService.login('vp.demo@example.com', 'demo1234');

    await tester.pumpWidget(const MaterialApp(
      home: Form6AScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Form 6A'), findsOneWidget);
    expect(find.text('Teaching Faculties'), findsOneWidget);
    expect(find.text('Vithuto Rhetso'), findsOneWidget);
    expect(find.text('Vitonu Neikha'), findsOneWidget);

    // Initial state: Form 6A is already submitted and under review
    // Expand Vitonu Neikha - in submitted mode, action buttons (Deactivate/Remove) are NOT present
    await tester.tap(find.text('Vitonu Neikha'));
    await tester.pumpAndSettle();
    expect(find.text('M.Sc with B.Ed'), findsOneWidget);
    expect(find.text('• Class 8 (Science)'), findsOneWidget);
    expect(find.text('Deactivate'), findsNothing);
    expect(find.text('Remove'), findsNothing);

    // Scroll down to the submitted state buttons
    await tester.scrollUntilVisible(
      find.text('Edit Submitted Form 6A'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Submitted Form 6A'), findsOneWidget);
    expect(find.text('Your Form 6A Submission is under-review'), findsOneWidget);

    // Tap "Edit Submitted Form 6A" to enter editing mode
    await tester.tap(find.text('Edit Submitted Form 6A'));
    await tester.pumpAndSettle();

    // Now in editing mode, scroll back up and verify Deactivate & Remove are visible
    await tester.scrollUntilVisible(
      find.text('Vitonu Neikha'),
      -500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Deactivate'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    // Toggle Deactivate
    await tester.tap(find.widgetWithText(OutlinedButton, 'Deactivate'));
    await tester.pumpAndSettle();
    expect(find.text('Verify'), findsOneWidget);
    expect(find.text('Vitonu Neikha deactivated'), findsOneWidget);

    // Toggle Verify back
    await tester.tap(find.widgetWithText(OutlinedButton, 'Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate'), findsOneWidget);
    expect(find.text('Vitonu Neikha verified successfully'), findsOneWidget);

    // Remove staff
    await tester.tap(find.widgetWithText(OutlinedButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Vitonu Neikha removed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    // Undo removal
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Vitonu Neikha'), findsOneWidget);

    // Scroll down to the confirmation checkbox and submit button
    await tester.scrollUntilVisible(
      find.text('Submit Form 6A'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Confirmation Checkbox and Submit
    expect(find.text('I confirm that all the mentioned faculties are part of the school as of 27th November, 2026'), findsOneWidget);
    expect(find.text('Submit Form 6A'), findsOneWidget);

    // Tap Checkbox to confirm
    await tester.tap(find.text('I confirm that all the mentioned faculties are part of the school as of 27th November, 2026'));
    await tester.pumpAndSettle();

    // Tap Submit Form 6A
    await tester.tap(find.text('Submit Form 6A'));
    await tester.pump(const Duration(milliseconds: 500));
    // During submission, spinner overlay is visible
    expect(find.byType(Image), findsWidgets);

    // Complete the submission delay
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Verify submitted state with edit button and under-review banner
    expect(find.text('Edit Submitted Form 6A'), findsOneWidget);
    expect(find.text('Your Form 6A Submission is under-review'), findsOneWidget);
  });

  testWidgets('Form6BScreen renders non-teaching staff, stepper add/remove, and submission flow', (WidgetTester tester) async {
    AuthService.loginAs(AuthService.mockAccounts[1]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(
      home: Form6BScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    // Initial Submitted View (Screenshot 1)
    expect(find.text('Form 6B'), findsOneWidget);
    expect(find.text('2604 - Viswema Baptist School, Viswema'), findsOneWidget);
    expect(find.text('Non-Teaching Staff'), findsOneWidget);
    expect(find.text('Nothure neikha'), findsOneWidget);
    expect(find.text('Zevichonu kikhi'), findsOneWidget);
    expect(find.text('Edit Submitted Form 6B'), findsOneWidget);
    expect(find.text('Your Form 6B Submission is under-review'), findsOneWidget);

    // Tap Edit to enter Edit Mode (Screenshot 2)
    await tester.tap(find.text('Edit Submitted Form 6B'));
    await tester.pumpAndSettle();

    // Verify stepper counter showing 2 and entry headers
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Staff #1'), findsOneWidget);
    expect(find.text('Staff #2'), findsOneWidget);
    expect(find.text('Remove'), findsWidgets);

    // Tap [+] to add 3rd staff member (Screenshot 3)
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    // Tap [-] to decrement back to 2
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    // Scroll down to confirmation checkbox and submit button (Screenshot 2 & 4)
    await tester.scrollUntilVisible(
      find.text('Submit Form 6B'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('I confirm that all the mentioned non-teaching staff are part of the school as of 28th November, 2026'), findsOneWidget);
    expect(find.text('Submit Form 6B'), findsOneWidget);

    // Tap Checkbox to confirm (Screenshot 4)
    await tester.tap(find.text('I confirm that all the mentioned non-teaching staff are part of the school as of 28th November, 2026'));
    await tester.pumpAndSettle();

    // Tap Submit Form 6B
    await tester.tap(find.text('Submit Form 6B'));
    await tester.pump(const Duration(milliseconds: 500));
    // During submission, spinner overlay is visible
    expect(find.byType(Image), findsWidgets);

    // Complete the submission delay
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Verify transition back to submitted state
    expect(find.text('Edit Submitted Form 6B'), findsOneWidget);
    expect(find.text('Your Form 6B Submission is under-review'), findsOneWidget);
  });

  testWidgets('Form6CScreen renders class-wise student statistics, totals table, edit mode, and submission flow', (WidgetTester tester) async {
    AuthService.loginAs(AuthService.mockAccounts[1]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(
      home: Form6CScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    // Initial Submitted View (Screenshots 1 & 2)
    expect(find.text('Form 6C'), findsOneWidget);
    expect(find.text('2604 - Viswema Baptist School, Viswema'), findsOneWidget);
    expect(find.text('Pre-Primary'), findsOneWidget);
    expect(find.text('Class 1'), findsOneWidget);
    expect(find.text('Class 2'), findsOneWidget);

    // Scroll to the bottom to verify totals table and submitted buttons
    await tester.scrollUntilVisible(
      find.text('Edit Submitted Form 6C'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Verify Summary Totals Table
    expect(find.text('Total Boys'), findsOneWidget);
    expect(find.text('Total Girls'), findsOneWidget);
    expect(find.text('Total Sections'), findsOneWidget);
    expect(find.descendant(of: find.byType(Table), matching: find.text('117')), findsOneWidget);
    expect(find.descendant(of: find.byType(Table), matching: find.text('106')), findsOneWidget);
    expect(find.descendant(of: find.byType(Table), matching: find.text('11')), findsOneWidget);

    // Submitted state buttons
    expect(find.text('Edit Submitted Form 6C'), findsOneWidget);
    expect(find.text('Your Form 6C Submission is under-review'), findsOneWidget);

    // Tap "Edit Submitted Form 6C" to enter Edit Mode (Screenshot 3)
    await tester.tap(find.text('Edit Submitted Form 6C'));
    await tester.pumpAndSettle();

    // Check confirmation checkbox text and Submit Form 6C button
    expect(find.text('I confirm that all the mentioned students are part of the school as of 28th November, 2026'), findsOneWidget);
    expect(find.text('Submit Form 6C'), findsOneWidget);

    // Scroll up to Pre-Primary and edit boys count
    await tester.scrollUntilVisible(
      find.text('Pre-Primary'),
      -500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Pre-Primary boys is the first TextFormField
    final boysFields = find.byType(TextFormField);
    expect(boysFields, findsWidgets);
    await tester.enterText(boysFields.first, '25');
    await tester.pumpAndSettle();

    // Scroll back down to totals table
    await tester.scrollUntilVisible(
      find.text('Submit Form 6C'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Totals should now show 119 (117 - 23 + 25 = 119)
    expect(find.text('119'), findsOneWidget);

    // Tap Checkbox to confirm (Screenshot 4)
    await tester.tap(find.text('I confirm that all the mentioned students are part of the school as of 28th November, 2026'));
    await tester.pumpAndSettle();

    // Tap Submit Form 6C
    await tester.tap(find.text('Submit Form 6C'));
    await tester.pump(const Duration(milliseconds: 500));
    // During submission, spinner overlay is visible
    expect(find.byType(Image), findsWidgets);

    // Complete the submission delay
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Verify transition back to submitted state
    expect(find.text('Edit Submitted Form 6C'), findsOneWidget);
    expect(find.text('Your Form 6C Submission is under-review'), findsOneWidget);
  });

  testWidgets('Form6DScreen renders empty state illustration and class 11-12 notice banner', (WidgetTester tester) async {
    AuthService.loginAs(AuthService.mockAccounts[1]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(
      home: Form6DScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Form 6D'), findsOneWidget);
    expect(find.text('2604 - Viswema Baptist School, Viswema'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(find.text('Form 6D will only list faculties who are teaching in Class 11 and 12'), findsOneWidget);
  });

  testWidgets('Center Superintendent (Special Case) renders exact 4-card Home, Profile, and Newman Staffs', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final error = AuthService.login('cs.special.demo@example.com', 'demo1234');
    expect(error, isNull);

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Fr. Kevishi Solomon'), findsOneWidget);
    expect(find.text('cs.special.demo@example.com'), findsOneWidget);
    expect(find.text('Center Superintendent'), findsOneWidget);
    expect(find.text('View\nProfile'), findsOneWidget);
    expect(find.text('View\nColleagues'), findsOneWidget);
    expect(find.text('Important\nNotices'), findsOneWidget);
    expect(find.text('Question\nPaper'), findsOneWidget);
    expect(find.text('Account Verified • Active Official Session'), findsNothing);

    // Navigate to View Profile
    await tester.tap(find.text('View\nProfile'));
    await tester.pumpAndSettle();
    expect(find.text('Newman Hr. Sec. School, Tobu'), findsOneWidget);
    expect(find.text('Mon, Nagaland'), findsOneWidget);
    expect(find.text('9862259443'), findsOneWidget);
    expect(find.text('• Class 12 (History)'), findsOneWidget);
  });

  testWidgets('Teachers and Center Superintendents cannot edit colleagues or create events', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    for (final cred in [
      ['teacher.demo@example.com', 'demo1234'],
      ['cs.special.demo@example.com', 'demo1234'],
      ['cs.demo@example.com', 'demo1234'],
    ]) {
      AuthService.login(cred[0], cred[1]);

      // EventsScreen must NOT show Create Event
      await tester.pumpWidget(const MaterialApp(
        home: EventsScreen(),
        onGenerateRoute: RouteGenerator.generateRoute,
      ));
      await tester.pumpAndSettle();
      expect(find.text('Create Event'), findsNothing);

      // ColleaguesScreen must NOT show Deactivate/Verify/Remove when expanding a card
      await tester.pumpWidget(const MaterialApp(
        home: ColleaguesScreen(),
        onGenerateRoute: RouteGenerator.generateRoute,
      ));
      await tester.pumpAndSettle();
      final firstTeacher = find.text('Teacher').first;
      await tester.tap(firstTeacher);
      await tester.pumpAndSettle();
      expect(find.text('Deactivate'), findsNothing);
      expect(find.text('Verify'), findsNothing);
      expect(find.text('Remove'), findsNothing);
    }
  });

  testWidgets('Headmaster login renders 5-card Home, Profile, and Form 6 for Govt. High School, L.Longidang', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final error = AuthService.login('headmaster.demo@example.com', 'demo1234');
    expect(error, isNull);

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('R. CHIPENO MURRY'), findsOneWidget);
    expect(find.text('headmaster.demo@example.com'), findsOneWidget);
    expect(find.text('Principal / HM'), findsOneWidget);
    expect(find.text('View\nProfile'), findsOneWidget);
    expect(find.text('View\nColleagues'), findsOneWidget);
    expect(find.text('Important\nNotices'), findsOneWidget);
    expect(find.text('Question\nPaper'), findsOneWidget);
    expect(find.text('Form 6\nSubmit'), findsOneWidget);

    await tester.tap(find.text('Form 6\nSubmit'));
    await tester.pumpAndSettle();
    expect(find.text('Form 6'), findsOneWidget);
    expect(find.text('8221 - Govt. High School, L.Longidang'), findsOneWidget);
  });

  testWidgets('NBSE Officer login renders Attendance Dashboard and Consignment Tracking', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final error = AuthService.login('officer.demo@example.com', 'demo1234');
    expect(error, isNull);

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Abhishek Kumar'), findsOneWidget);
    expect(find.text('officer.demo@example.com'), findsOneWidget);
    expect(find.text('NBSE Officer'), findsOneWidget);
    expect(find.text('Mark IN Attendance'), findsOneWidget);
    expect(find.text('Total\nAttendance'), findsOneWidget);
    expect(find.text('Events\nConducted'), findsOneWidget);
    expect(find.text('Consignment\nTracking'), findsOneWidget);
    expect(find.text('Daily Attendance Log'), findsOneWidget);
    expect(find.text('You have not Checked-In yet'), findsOneWidget);
    expect(find.text('You have not Checked-Out yet'), findsOneWidget);

    await tester.tap(find.text('Consignment\nTracking'));
    await tester.pumpAndSettle();
    expect(find.text('Consignment Tracking'), findsOneWidget);
    expect(find.text('Click Photo of Consignment'), findsOneWidget);
    expect(find.text('Total Number of Packets'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });

  testWidgets('Form 6 Assistant login renders DA2 Attendance Dashboard and hides Create Event', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final error = AuthService.login('f6assistant.demo@example.com', 'demo1234');
    expect(error, isNull);

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('DA2'), findsOneWidget);
    expect(find.text('f6assistant.demo@example.com'), findsOneWidget);
    expect(find.text('Form 6 Assistant'), findsOneWidget);
    expect(find.text('Mark IN Attendance'), findsOneWidget);
    expect(find.text('Consignment\nTracking'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Create Event'), findsNothing);
  });

  testWidgets('Subject Coordinator (bw12) login renders Attendance Dashboard and hides Create Event', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final error = AuthService.login('coord.bw.demo@example.com', 'demo1234');
    expect(error, isNull);

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Subject Coordinator'), findsNWidgets(2));
    expect(find.text('coord.bw.demo@example.com'), findsOneWidget);
    expect(find.text('Mark IN Attendance'), findsOneWidget);
    expect(find.text('Consignment\nTracking'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Create Event'), findsNothing);
  });

  testWidgets('Super Admin login renders Attendance Dashboard and Consignment Tracking', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final error = AuthService.login('admin.demo@example.com', 'demo1234');
    expect(error, isNull);

    await tester.pumpWidget(const MaterialApp(
      home: MainNavigationScreen(),
      onGenerateRoute: RouteGenerator.generateRoute,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Super Admin'), findsNWidgets(2));
    expect(find.text('admin.demo@example.com'), findsOneWidget);
    expect(find.text('Mark IN Attendance'), findsOneWidget);
    expect(find.text('Total\nAttendance'), findsOneWidget);
    expect(find.text('Events\nConducted'), findsOneWidget);
    expect(find.text('Consignment\nTracking'), findsOneWidget);
    expect(find.text('Daily Attendance Log'), findsOneWidget);
  });
}
