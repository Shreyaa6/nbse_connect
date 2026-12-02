import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../features/auth/data/models/user_model.dart';
import 'attendance_notification_service.dart';
import 'firebase_service.dart';

/// Predefined mock account entity for testing credentials and role-based login.
class MockAccount {
  final String role;
  final String email;
  final String password;
  final String name;
  final String phone;
  final String gender;
  final String school;
  final String schoolCode;
  final String district;
  final bool isVerified;
  final String? photoPath;

  const MockAccount({
    required this.role,
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
    required this.gender,
    required this.school,
    this.schoolCode = '2604',
    this.district = 'Kohima',
    this.isVerified = true,
    this.photoPath,
  });

  UserModel toUserModel() {
    return UserModel(
      id: email.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_'),
      name: name,
      email: email,
      role: role,
      phone: phone,
      gender: gender,
      school: school,
      schoolCode: schoolCode,
      district: district,
      isVerified: isVerified,
      photoPath: photoPath,
    );
  }
}

/// Central Authentication & User Session Service.
///
/// Current Mode: Role-based mock credentials directory & quick role toggle.
/// Future Mode: Decoupled service layer ready to connect Firebase Auth & Cloud Firestore.
/// When integrating Firebase:
///   1. Call `FirebaseAuth.instance.signInWithEmailAndPassword(email, password)`
///   2. Fetch user profile & role from `FirebaseFirestore.instance.collection('users').doc(uid)`
///   3. Update `currentUserNotifier.value` with the returned `UserModel`.
class AuthService {
  AuthService._();

  /// Official pre-configured credentials provided for role-based login.
  static const List<MockAccount> mockAccounts = [
    MockAccount(
      role: 'Teacher',
      email: 'teacher.demo@example.com',
      password: 'demo1234',
      name: 'Solo Martha',
      phone: '+91 9862000001',
      gender: 'Female',
      school: 'Govt. Hr. Sec. School, Kohima',
      schoolCode: '1012',
      district: 'Kohima',
      isVerified: true,
    ),
    MockAccount(
      role: 'Vice Principal / Assistant HM',
      email: 'vp.demo@example.com',
      password: 'demo1234',
      name: 'Vithuto Rhetso',
      phone: '9612680384',
      gender: 'Male',
      school: 'Viswema Baptist School, Viswema',
      schoolCode: '2604',
      district: 'Kohima',
      isVerified: true,
      photoPath: 'assets/images/vithuto_avatar.png',
    ),
    MockAccount(
      role: 'Center Superintendent',
      email: 'cs.demo@example.com',
      password: 'demo1234',
      name: 'L TIAMEREN LONGKUMER',
      phone: '9615104476',
      gender: 'Male',
      school: 'Govt. Hr. Sec. School, Bhandari',
      schoolCode: '8102',
      district: 'Wokha',
      isVerified: true,
      photoPath: 'assets/images/ghss_bhandari_avatar.png',
    ),
    MockAccount(
      role: 'Center Superintendent (Special Case)',
      email: 'cs.special.demo@example.com',
      password: 'demo1234',
      name: 'Fr. Kevishi Solomon',
      phone: '9862259443',
      gender: 'Male',
      school: 'Newman Hr. Sec. School, Tobu',
      schoolCode: '5303',
      district: 'Mon',
      isVerified: true,
      photoPath: 'assets/images/kevishi_avatar.png',
    ),
    MockAccount(
      role: 'Form 6 Assistant',
      email: 'f6assistant.demo@example.com',
      password: 'demo1234',
      name: 'DA2',
      phone: '+91 9862000005',
      gender: 'Male',
      school: 'NBSE Examination Branch',
      schoolCode: '0002',
      district: 'Kohima',
      isVerified: true,
    ),
    MockAccount(
      role: 'Headmaster',
      email: 'headmaster.demo@example.com',
      password: 'demo1234',
      name: 'R. CHIPENO MURRY',
      phone: '7085284457',
      gender: 'Female',
      school: 'Govt. High School, L.Longidang',
      schoolCode: '8221',
      district: 'Wokha',
      isVerified: true,
      photoPath: 'assets/images/chipeno_avatar.png',
    ),
    MockAccount(
      role: 'NBSE Officer',
      email: 'officer.demo@example.com',
      password: 'demo1234',
      name: 'Abhishek Kumar',
      phone: '+91 9862000007',
      gender: 'Male',
      school: 'NBSE Head Office, Kohima',
      schoolCode: '0001',
      district: 'Kohima',
      isVerified: true,
      photoPath: 'assets/images/abhishek_avatar.png',
    ),
    MockAccount(
      role: 'Subject Coordinator',
      email: 'coord.bw.demo@example.com',
      password: 'demo1234',
      name: 'Subject Coordinator',
      phone: '+91 9862000008',
      gender: 'Male',
      school: 'NBSE Academic Division',
      schoolCode: '0003',
      district: 'Kohima',
      isVerified: true,
    ),
    MockAccount(
      role: 'Principal',
      email: 'principal.demo@example.com',
      password: 'demo1234',
      name: 'Mughato Zhimo',
      phone: '+91 9862000009',
      gender: 'Male',
      school: 'Zonal Guide Hr. Sec. School',
      schoolCode: '2105',
      district: 'Dimapur',
      isVerified: false,
      photoPath: 'assets/images/mughato_avatar.png',
    ),
    MockAccount(
      role: 'Subject Coordinator',
      email: 'coord.maths.demo@example.com',
      password: 'demo1234',
      name: 'Subject Coordinator (Maths)',
      phone: '+91 9862000010',
      gender: 'Female',
      school: 'NBSE Academic Division (Maths)',
      schoolCode: '0004',
      district: 'Kohima',
      isVerified: true,
    ),
    MockAccount(
      role: 'Super Admin',
      email: 'admin.demo@example.com',
      password: 'demo1234',
      name: 'Super Admin',
      phone: '+91 9862000011',
      gender: 'Male',
      school: 'Niti Technologies / NBSE Admin Portal',
      schoolCode: '0000',
      district: 'Kohima',
      isVerified: true,
    ),
    // Fallback development account
    MockAccount(
      role: 'Teacher',
      email: 'dev.teacher.demo@example.com',
      password: 'demo1234',
      name: 'Shreya Narayani',
      phone: '+91 9905904351',
      gender: 'Female',
      school: 'Govt. High School, Kohima',
      schoolCode: '1015',
      district: 'Kohima',
      isVerified: false,
    ),
  ];

  /// Currently authenticated user session notifier.
  static final ValueNotifier<UserModel?> currentUserNotifier =
      ValueNotifier<UserModel?>(mockAccounts.first.toUserModel());

  /// Convenience getter for the current user.
  static UserModel get currentUser =>
      currentUserNotifier.value ?? mockAccounts.first.toUserModel();

  /// Attempts to authenticate with the provided [email] and [password].
  ///
  /// Returns `null` on success, or an error message string on failure.
  static String? login(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanEmail.isEmpty) {
      return 'Please enter your Email ID';
    }
    if (cleanPass.isEmpty) {
      return 'Please enter your Password';
    }

    // Match against official pre-configured accounts
    final account = mockAccounts.cast<MockAccount?>().firstWhere(
      (acc) =>
          acc?.email.toLowerCase() == cleanEmail && acc?.password == cleanPass,
      orElse: () => null,
    );

    if (account != null) {
      currentUserNotifier.value = account.toUserModel();
      return null;
    }

    // Fallback: If exact email matches but wrong password
    final emailExists = mockAccounts.any(
      (acc) => acc.email.toLowerCase() == cleanEmail,
    );
    if (emailExists) {
      return 'Incorrect password. Please verify your password.';
    }

    return 'Invalid credentials. Please check your Email and Password or use the quick role toggle below.';
  }

  /// Authenticates against live Firebase Auth + `users` Firestore collection
  /// when Firebase is initialized, falling back to [login] in offline tests.
  static Future<String?> loginWithFirebase(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanEmail.isEmpty) {
      return 'Please enter your Email ID';
    }
    if (cleanPass.isEmpty) {
      return 'Please enter your Password';
    }

    if (!FirebaseService.isAvailable) {
      return login(email, password);
    }

    try {
      final credential = await FirebaseService.auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPass,
      );
      final uid = credential.user?.uid ?? '';
      final firestoreProfile = await FirebaseService.fetchUserProfile(
        uid: uid,
        email: email.trim(),
      );

      if (firestoreProfile != null) {
        currentUserNotifier.value = firestoreProfile;
        return null;
      }

      // If Firebase Auth succeeded but no `users` doc was matched, fall back to
      // matching mock account metadata or basic FirebaseUser info.
      final mockMatch = mockAccounts.cast<MockAccount?>().firstWhere(
        (acc) => acc?.email.toLowerCase() == cleanEmail,
        orElse: () => null,
      );
      if (mockMatch != null) {
        currentUserNotifier.value = mockMatch.toUserModel().copyWith(id: uid);
      } else {
        currentUserNotifier.value = UserModel(
          id: uid,
          name: credential.user?.displayName ?? 'NBSE User',
          email: credential.user?.email ?? cleanEmail,
          role: 'Teacher',
          isVerified: true,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
        case 'invalid-email':
          return 'No account found for this Email ID.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password. Please verify your credentials.';
        case 'too-many-requests':
          return 'Too many login attempts. Please try again later.';
        default:
          return e.message ?? 'Authentication failed. Please try again.';
      }
    } catch (e) {
      return 'Unable to sign in right now. Please check your connection.';
    }
  }

  /// Registers a new account in Firebase Auth + `users` Firestore collection
  /// and sets [currentUserNotifier] to the newly created user.
  static Future<String?> registerWithFirebase({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String role,
    Uint8List? photoBytes,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanPass = password.trim();
    final cleanPhone = phone.trim();

    if (cleanName.isEmpty) return 'Please enter your Full Name';
    if (cleanEmail.isEmpty) return 'Please enter your Email ID';
    if (cleanPass.length < 6) return 'Password must be at least 6 characters';
    if (cleanPhone.isEmpty) return 'Please enter your Phone Number';

    final normalizedRole = switch (role) {
      'Principal / Headmaster / Headmistress' => 'Principal',
      'Vice Principal / Assistant Headmaster' => 'Vice Principal / Assistant HM',
      'Center Superintendent / Assignee' => 'Center Superintendent',
      _ => role,
    };

    if (!FirebaseService.isAvailable) {
      currentUserNotifier.value = UserModel(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName,
        email: cleanEmail,
        role: normalizedRole,
        phone: cleanPhone,
        gender: gender,
        school: 'NBSE Affiliated School',
        schoolCode: '',
        district: '',
        isVerified: false,
        photoBytes: photoBytes,
      );
      return null;
    }

    try {
      final credential = await FirebaseService.auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPass,
      );
      final uid = credential.user?.uid ?? '';
      String datasetUrl = '';
      if (photoBytes != null) {
        final safeName = cleanName.replaceAll(RegExp(r'\s+'), '');
        datasetUrl = await FirebaseService.uploadImageBytes(
              storagePath: 'datasets/${safeName}_passport_${DateTime.now().millisecondsSinceEpoch % 10000000}',
              bytes: photoBytes,
            ) ??
            '';
      }

      await FirebaseService.createUserProfile(
        uid: uid,
        fullName: cleanName,
        email: cleanEmail,
        password: cleanPass,
        phone: cleanPhone,
        gender: gender,
        role: normalizedRole,
        datasetUrl: datasetUrl,
      );

      currentUserNotifier.value = UserModel(
        id: uid,
        name: cleanName,
        email: cleanEmail,
        role: normalizedRole,
        phone: cleanPhone,
        gender: gender,
        school: 'NBSE Affiliated School',
        schoolCode: '',
        district: '',
        isVerified: false,
        photoBytes: photoBytes,
        photoPath: datasetUrl.isNotEmpty ? datasetUrl : null,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'An account already exists for this Email ID.';
        case 'invalid-email':
          return 'Please enter a valid Email ID.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        default:
          return e.message ?? 'Registration failed. Please try again.';
      }
    } catch (e) {
      return 'Unable to register right now. Please check your connection.';
    }
  }

  /// Immediately logs in as a specified [account] (used by the Quick Role Toggle).
  static void loginAs(MockAccount account) {
    currentUserNotifier.value = account.toUserModel();
  }

  /// Updates profile information for the current user session.
  static void updateProfile({
    String? name,
    String? phone,
    String? gender,
    String? school,
    Uint8List? photoBytes,
    String? photoPath,
  }) {
    if (currentUserNotifier.value != null) {
      final updated = currentUserNotifier.value!.copyWith(
        name: name,
        phone: phone,
        gender: gender,
        school: school,
        photoBytes: photoBytes,
        photoPath: photoPath,
      );
      currentUserNotifier.value = updated;
      if (FirebaseService.isAvailable) {
        FirebaseService.updateUserProfile(updated).catchError((_) {});
      }
    }
  }

  /// Logs out the current user session and clears credentials.
  static void logout() {
    currentUserNotifier.value = null;
    AttendanceNotificationService.cancelAll();
    if (FirebaseService.isAvailable) {
      FirebaseService.auth.signOut().catchError((_) {});
    }
  }
}
