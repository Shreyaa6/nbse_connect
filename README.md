# NBSE Connect

A modular, scalable Flutter application structure for the **Nagaland Board of School Education (NBSE)** portal, built following **Feature-First Clean Architecture** principles.

---

## 📁 Project Architecture & Directory Structure

```
nbse_connect/
├── assets/                                 # Static application assets
│   ├── fonts/                              # Custom typography fonts
│   ├── icons/                              # SVG / PNG icons
│   └── images/                             # Illustrations, logos, and banners
├── lib/
│   ├── main.dart                           # Application bootstrap & entry point
│   ├── app.dart                            # Root MaterialApp widget & theme configuration
│   │
│   ├── core/                               # Global & shared cross-feature logic
│   │   ├── constants/                      # Global constants & configurations
│   │   │   ├── api_endpoints.dart          # Backend API routes
│   │   │   ├── app_colors.dart             # Brand color palette (Light & Dark)
│   │   │   └── app_constants.dart          # App metadata, keys, timeouts
│   │   ├── network/                        # Network layer contracts & exceptions
│   │   │   ├── api_client.dart             # HTTP/Dio client interface
│   │   │   └── api_exceptions.dart         # Typed application exceptions
│   │   ├── routes/                         # App routing setup
│   │   │   ├── app_routes.dart             # Named route path constants
│   │   │   └── route_generator.dart        # Dynamic route resolution
│   │   ├── theme/                          # Material 3 styling
│   │   │   └── app_theme.dart              # Light & Dark ThemeData
│   │   ├── utils/                          # Helper functions & utilities
│   │   │   ├── extensions.dart             # BuildContext extensions
│   │   │   ├── formatters.dart             # Text and date formatting
│   │   │   └── validators.dart             # Input validation logic
│   │   └── widgets/                        # Reusable UI component library
│   │       ├── custom_button.dart          # Button with loading state
│   │       ├── custom_text_field.dart       # Standard styled input field
│   │       ├── error_view.dart             # Error screen with retry action
│   │       └── loading_indicator.dart       # Adaptive progress spinner
│   │
│   └── features/                           # Feature modules (Feature-First)
│       ├── auth/                           # Authentication & Onboarding
│       │   ├── data/
│       │   │   ├── models/user_model.dart  # UserModel entity
│       │   │   └── repositories/           # AuthRepository & mock implementation
│       │   └── presentation/screens/       # LoginScreen, RegisterScreen
│       ├── teacher_profile/                # Teacher & Staff Profile Experience
│       │   └── presentation/screens/       # AddExperienceScreen (School & Class matrix)
│       ├── navigation/                     # App navigation scaffold
│       │   └── presentation/screens/       # MainNavigationScreen (Home, Events, Settings)
│       ├── home/                           # Home dashboard feature
│       │   ├── data/
│       │   │   └── models/announcement_model.dart # Circulars & Notices model
│       │   └── presentation/
│       │       ├── screens/home_screen.dart # Dashboard (Verification, Profile, Actions)
│       │       └── widgets/announcement_card.dart
│       ├── events/                         # Board Examinations & Calendar
│       │   └── presentation/screens/       # EventsScreen (Schedules, Deadlines)
│       ├── settings/                       # Settings & Profile
│       │   └── presentation/screens/       # SettingsScreen
│       └── splash/                         # Startup splash feature
│           └── presentation/screens/       # SplashScreen
│
└── test/                                   # Unit and widget tests
    └── widget_test.dart                    # Splash and smoke test
```

---

## 🚀 Key Modules & Screen Workflows

1. **Authentication & Registration (`lib/features/auth`)**:
   - Multi-role registration (Teacher, Principal, Board Official).
   - Gender, contact details, and credentials validation.
2. **Teacher Experience & Qualification (`lib/features/teacher_profile`)**:
   - District selection & searchable school selection (e.g. `2207 - Govt. High School, Sendenyu`).
   - Teaching experience, qualification selector, and class-level teaching matrix (Pre-Primary through Class 12).
3. **Dashboard & Circulars (`lib/features/home`)**:
   - Teacher profile summary card and verification status badge.
   - Quick action grid: *View Profile*, *View Colleagues*, *Important Notices*, *Form 6 Tracking*.
   - Live notices and examination circulars feed.
4. **Events & Examinations (`lib/features/events`)**:
   - HSLC / HSSLC final examination schedules and submission deadlines.
5. **Main Shell Navigation (`lib/features/navigation`)**:
   - Bottom navigation bar bridging *Home*, *Events*, and *Settings*.

---

## 🛠️ Verification & Development Commands

```bash
# Get dependencies
flutter pub get

# Static analysis (Linting & type safety)
flutter analyze

# Run unit & widget tests
flutter test

# Run app on simulator or connected device
flutter run
```
