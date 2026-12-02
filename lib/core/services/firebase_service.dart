import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../features/auth/data/models/user_model.dart';

/// Central Firebase integration layer mapped 1:1 to the existing
/// `nbse-nagaland` Firestore collections and Firebase Storage paths.
class FirebaseService {
  FirebaseService._();

  static bool get isAvailable => Firebase.apps.isNotEmpty;

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;

  /// Cached map of lowercased district -> sorted `"schoolID - schoolName"` entries.
  static Map<String, List<String>>? _cachedSchoolsByDistrict;

  /// Formats a DateTime like `"27th June, 2025"` matching Firestore's date strings.
  static String formatOrdinalDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final d = date.day;
    final suffix = (d >= 11 && d <= 13)
        ? 'th'
        : switch (d % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$d$suffix ${months[date.month - 1]}, ${date.year}';
  }

  /// Formats a DateTime like `"09:39AM"` matching `time_marked` in Firestore.
  static String formatTimeMarked(DateTime date) {
    final hour24 = date.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final h = hour12.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m$period';
  }

  /// Uploads raw image bytes to Firebase Storage and returns its download URL.
  static Future<String?> uploadImageBytes({
    required String storagePath,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    if (!isAvailable) return null;
    final ref = storage.ref().child(storagePath);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  /// Fetches a user document from `users` by `userID`, falling back to `email`.
  static Future<UserModel?> fetchUserProfile({
    required String uid,
    required String email,
  }) async {
    if (!isAvailable) return null;
    final trimmedEmail = email.trim();
    final lowerEmail = trimmedEmail.toLowerCase();

    QuerySnapshot<Map<String, dynamic>> snap = await firestore
        .collection('users')
        .where('userID', isEqualTo: uid)
        .limit(1)
        .get();

    if (snap.docs.isEmpty && trimmedEmail.isNotEmpty) {
      snap = await firestore
          .collection('users')
          .where('email', isEqualTo: trimmedEmail)
          .limit(1)
          .get();
    }

    if (snap.docs.isEmpty && lowerEmail.isNotEmpty && lowerEmail != trimmedEmail) {
      snap = await firestore
          .collection('users')
          .where('email', isEqualTo: lowerEmail)
          .limit(1)
          .get();
    }

    if (snap.docs.isEmpty) return null;
    final doc = snap.docs.first;
    return userFromFirestore(doc.id, doc.data());
  }

  /// Maps a Firestore `users` document into [UserModel].
  static UserModel userFromFirestore(String docId, Map<String, dynamic> data) {
    final subjects = <String>[];
    if (data['isPrePrimary'] == true) {
      subjects.add('Pre-Primary to Class 7');
    }
    void addClass(String flagKey, String subjKey, String label) {
      final hasFlag = data[flagKey] == true;
      final val = data[subjKey];
      final list = <String>[];
      if (val is List) {
        for (final item in val) {
          if (item.toString().trim().isNotEmpty) list.add(item.toString().trim());
        }
      } else if (val is String && val.trim().isNotEmpty) {
        list.add(val.trim());
      }
      if (list.isNotEmpty) {
        subjects.add('$label (${list.join(', ')})');
      } else if (hasFlag) {
        subjects.add('$label (Subject not specified)');
      }
    }

    addClass('isClass8', 'class8Subject', 'Class 8');
    addClass('isClass9', 'class9Subject', 'Class 9');
    addClass('isClass10', 'class10Subject', 'Class 10');
    addClass('isClass11', 'class11Subject', 'Class 11');
    addClass('isClass12', 'class12Subject', 'Class 12');

    return UserModel(
      id: (data['userID'] as String?)?.isNotEmpty == true
          ? data['userID'] as String
          : docId,
      name: data['fullName'] as String? ?? 'NBSE User',
      email: data['email'] as String? ?? '',
      role: data['type'] as String? ?? 'Teacher',
      phone: data['phone']?.toString() ?? '',
      gender: data['gender'] as String? ?? 'Female',
      school: data['schoolName'] as String? ?? 'NBSE Affiliated School',
      schoolCode: data['schoolID']?.toString() ?? '',
      district: data['district'] as String? ?? '',
      isVerified: data['isActive'] as bool? ?? false,
      photoPath: data['dataset'] as String?,
      experience: data['experiance']?.toString() ?? '',
      qualification: data['qualification']?.toString() ?? '',
      subjectsTeaching: subjects,
    );
  }

  /// Updates editable profile fields on the matching `users` document.
  static Future<void> updateUserProfile(UserModel user) async {
    if (!isAvailable) return;
    final snap = await firestore
        .collection('users')
        .where('userID', isEqualTo: user.id)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return;

    final updates = <String, dynamic>{
      'fullName': user.name,
      'phone': user.phone,
      'gender': user.gender,
    };
    if (user.photoPath != null && user.photoPath!.startsWith('http')) {
      updates['dataset'] = user.photoPath;
    }
    await snap.docs.first.reference.update(updates);
  }

  /// Creates a new user document in `users` matching the exact schema.
  static Future<void> createUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String role,
    required String datasetUrl,
  }) async {
    if (!isAvailable) return;
    await firestore.collection('users').add({
      'dataset': datasetUrl,
      'date_created': formatOrdinalDate(DateTime.now()),
      'email': email,
      'fullName': fullName,
      'gender': gender,
      'isActive': false,
      'password': password,
      'phone': phone,
      'pushToken': '',
      'type': role,
      'userID': uid,
    });
  }

  /// Updates employment/experience fields on the matching `users` document.
  static Future<void> updateUserExperience({
    required String userId,
    required String email,
    required Map<String, dynamic> fields,
  }) async {
    if (!isAvailable) return;
    QuerySnapshot<Map<String, dynamic>> snap = await firestore
        .collection('users')
        .where('userID', isEqualTo: userId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty && email.isNotEmpty) {
      snap = await firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
    }
    if (snap.docs.isNotEmpty) {
      await snap.docs.first.reference.update(fields);
    }
  }

  /// Fetches circulars from `circulars` collection.
  static Future<List<Map<String, dynamic>>> fetchCirculars() async {
    if (!isAvailable) return [];
    final snap = await firestore.collection('circulars').get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  /// Fetches events from `events` collection.
  static Future<List<Map<String, dynamic>>> fetchEvents() async {
    if (!isAvailable) return [];
    final snap = await firestore.collection('events').get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  /// Creates a new document in `events` collection.
  static Future<void> createEvent(Map<String, dynamic> eventData) async {
    if (!isAvailable) return;
    await firestore.collection('events').add(eventData);
  }

  /// Records a Check-In in `in_attendance`.
  static Future<void> markInAttendance({
    required UserModel user,
    required String location,
    required String selfieUrl,
    DateTime? now,
  }) async {
    if (!isAvailable) return;
    final dt = now ?? DateTime.now();
    await firestore.collection('in_attendance').add({
      'date_marked': formatOrdinalDate(dt),
      'email': user.email,
      'fullName': user.name,
      'isMarked': true,
      'location': location,
      'selfie_url': selfieUrl,
      'time_marked': formatTimeMarked(dt),
      'userID': user.id,
    });
  }

  /// Records a Check-Out in `out_attendance`.
  static Future<void> markOutAttendance({
    required UserModel user,
    required String location,
    required String selfieUrl,
    DateTime? now,
  }) async {
    if (!isAvailable) return;
    final dt = now ?? DateTime.now();
    await firestore.collection('out_attendance').add({
      'date_marked': formatOrdinalDate(dt),
      'email': user.email,
      'fullName': user.name,
      'isMarked': true,
      'location': location,
      'selfie_url': selfieUrl,
      'time_marked': formatTimeMarked(dt),
      'userID': user.id,
    });
  }

  /// Fetches today's Check-In / Check-Out & total attendance count for [userId].
  static Future<Map<String, dynamic>> fetchAttendanceSummary(String userId) async {
    if (!isAvailable) return {};
    final today = formatOrdinalDate(DateTime.now());
    final inSnap = await firestore
        .collection('in_attendance')
        .where('userID', isEqualTo: userId)
        .get();
    final outSnap = await firestore
        .collection('out_attendance')
        .where('userID', isEqualTo: userId)
        .get();

    Map<String, dynamic>? todayIn;
    for (final doc in inSnap.docs) {
      if (doc.data()['date_marked'] == today) {
        todayIn = doc.data();
        break;
      }
    }

    Map<String, dynamic>? todayOut;
    for (final doc in outSnap.docs) {
      if (doc.data()['date_marked'] == today) {
        todayOut = doc.data();
        break;
      }
    }

    return {
      'totalAttendance': inSnap.docs.length,
      'todayIn': todayIn,
      'todayOut': todayOut,
    };
  }

  /// Submits a helpdesk query to `helpdesk` collection.
  static Future<void> submitHelpdesk({
    required String name,
    required String email,
    required String phone,
    required String message,
  }) async {
    if (!isAvailable) return;
    await firestore.collection('helpdesk').add({
      'added_on': formatOrdinalDate(DateTime.now()),
      'email': email,
      'message': message,
      'name': name,
      'phone': phone,
    });
  }

  /// Fetches evaluator / appointment requests from `requests` for [userId].
  static Future<List<Map<String, dynamic>>> fetchRequests(String userId) async {
    if (!isAvailable || userId.isEmpty) return [];
    final snap = await firestore
        .collection('requests')
        .where('userID', isEqualTo: userId)
        .get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  /// Fetches colleague requests from `requests` for [schoolId] (or [schoolName]).
  static Future<List<Map<String, dynamic>>> fetchRequestsBySchool(
    String schoolId, {
    String schoolName = '',
  }) async {
    if (!isAvailable) return [];
    if (schoolId.isNotEmpty) {
      final snap = await firestore
          .collection('requests')
          .where('schoolID', isEqualTo: schoolId)
          .get();
      if (snap.docs.isNotEmpty) {
        return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      }
    }
    if (schoolName.isNotEmpty && schoolName != 'NBSE Affiliated School') {
      final snap = await firestore
          .collection('requests')
          .where('schoolName', isEqualTo: schoolName)
          .get();
      return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    }
    return [];
  }

  /// Updates bank details and acceptance status on a `requests` document.
  static Future<void> updateRequestBankDetails(
    String docId,
    Map<String, dynamic> fields,
  ) async {
    if (!isAvailable || docId.isEmpty) return;
    await firestore.collection('requests').doc(docId).update(fields);
  }

  /// Fetches staff members in `users` belonging to [schoolId] (or [schoolName]).
  static Future<List<Map<String, dynamic>>> fetchColleagues(
    String schoolId, {
    String schoolName = '',
  }) async {
    if (!isAvailable) return [];
    if (schoolId.isNotEmpty) {
      final snap = await firestore
          .collection('users')
          .where('schoolID', isEqualTo: schoolId)
          .get();
      if (snap.docs.isNotEmpty) {
        return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      }
    }
    if (schoolName.isNotEmpty && schoolName != 'NBSE Affiliated School') {
      final snap = await firestore
          .collection('users')
          .where('schoolName', isEqualTo: schoolName)
          .get();
      return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    }
    return [];
  }

  /// Fetches consignment tracking records from `consignment_tracking`.
  static Future<List<Map<String, dynamic>>> fetchConsignments() async {
    if (!isAvailable) return [];
    final snap = await firestore.collection('consignment_tracking').get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  /// Fetches a Form 6 document (e.g. `form6A_2026`) for [schoolId] (or [schoolName]).
  static Future<Map<String, dynamic>?> fetchForm6(
    String collectionName,
    String schoolId, {
    String schoolName = '',
  }) async {
    if (!isAvailable) return null;
    if (schoolId.isNotEmpty) {
      final snap = await firestore
          .collection(collectionName)
          .where('schoolID', isEqualTo: schoolId)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        return {'id': snap.docs.first.id, ...snap.docs.first.data()};
      }
    }
    if (schoolName.isNotEmpty && schoolName != 'NBSE Affiliated School') {
      final snap = await firestore
          .collection(collectionName)
          .where('schoolName', isEqualTo: schoolName)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        return {'id': snap.docs.first.id, ...snap.docs.first.data()};
      }
    }
    return null;
  }

  /// Creates or updates a Form 6 document in [collectionName].
  static Future<void> submitForm6(
    String collectionName,
    String schoolId,
    Map<String, dynamic> data,
  ) async {
    if (!isAvailable || schoolId.isEmpty) return;
    final snap = await firestore
        .collection(collectionName)
        .where('schoolID', isEqualTo: schoolId)
        .limit(1)
        .get();
    if (snap.docs.isNotEmpty) {
      await snap.docs.first.reference.set(data, SetOptions(merge: true));
    } else {
      await firestore.collection(collectionName).add(data);
    }
  }

  /// Fetches all unique schools across Form 6 & `users` collections grouped by district.
  static Future<Map<String, List<String>>> fetchAllSchoolsByDistrict() async {
    if (!isAvailable) return {};
    if (_cachedSchoolsByDistrict != null && _cachedSchoolsByDistrict!.isNotEmpty) {
      return _cachedSchoolsByDistrict!;
    }

    final Map<String, Set<String>> byDistrict = {};
    final Set<String> allSchools = {};

    void addSchool(dynamic distRaw, dynamic idRaw, dynamic nameRaw) {
      final id = idRaw?.toString().trim() ?? '';
      final name = nameRaw?.toString().trim() ?? '';
      if (name.isEmpty) return;
      final label = id.isNotEmpty ? '$id - $name' : name;
      final dist = distRaw?.toString().trim().toLowerCase() ?? '';
      allSchools.add(label);
      if (dist.isNotEmpty) {
        byDistrict.putIfAbsent(dist, () => <String>{}).add(label);
      }
    }

    final collections = [
      'form6A_2026',
      'form6A',
      'form6C_2026',
      'form6D_2026',
      'form6E_2026',
      'users',
    ];

    final snapshots = await Future.wait(
      collections.map(
        (c) => firestore.collection(c).get(),
      ),
    ).catchError((_) => <QuerySnapshot<Map<String, dynamic>>>[]);

    for (final snap in snapshots) {
      for (final doc in snap.docs) {
        final d = doc.data();
        addSchool(d['district'], d['schoolID'], d['schoolName']);
      }
    }

    final result = <String, List<String>>{};
    for (final entry in byDistrict.entries) {
      final list = entry.value.toList()..sort();
      result[entry.key] = list;
    }
    result['_all'] = allSchools.toList()..sort();
    _cachedSchoolsByDistrict = result;
    return result;
  }
}
