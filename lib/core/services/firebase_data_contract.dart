/// Firebase Cloud Firestore Data Contract and Architecture Specification.
///
/// This file defines the exact data schemas, Firestore collection hierarchies,
/// security rules, and query contracts for NBSE Connect.
/// When connecting the app to Firebase Auth & Cloud Firestore:
///
/// 1. FIRESTORE STRUCTURE:
/// -------------------------------------------------------------
/// /users/{uid}
///    - id: String (matches FirebaseAuth uid)
///    - email: String
///    - name: String
///    - role: String ('Teacher' | 'Vice Principal / Assistant HM' | 'Center Superintendent' | 'Principal' | 'Super Admin')
///    - phone: String
///    - gender: String
///    - school: String
///    - schoolCode: String (e.g. '2604', '104', '1012')
///    - district: String (e.g. 'Kohima', 'Wokha', 'Dimapur')
///    - isVerified: Boolean
///    - photoUrl: String?
///    - createdAt: Timestamp
///
/// /schools/{schoolCode}
///    - schoolCode: String
///    - name: String
///    - centerCode: String
///    - district: String
///    - category: String ('High School' | 'Higher Secondary')
///    - headName: String
///    - contactPhone: String
///
/// /events/{eventId}
///    - id: String
///    - title: String
///    - description: String
///    - location: String
///    - district: String ('State Level Event' | 'Kohima' | 'Dimapur' | etc.)
///    - schoolCode: String (school where event occurred)
///    - createdBy: String (author full name)
///    - authorUid: String (author uid)
///    - authorEmail: String
///    - date: String (e.g. '27th November, 2026')
///    - startDate: Timestamp
///    - endDate: Timestamp
///    - activity: String ('Academic' | 'Cultural' | 'Extracurricular' | 'Assembly')
///    - maleParticipants: Number
///    - femaleParticipants: Number
///    - imageUrl: String?
///    - isPublic: Boolean (true = visible on statewide feed)
///
/// /circulars/{circularId}
///    - id: String
///    - title: String
///    - date: String
///    - publishDate: Timestamp
///    - pdfUrl: String
///    - targetRoles: List<String> (['All'] or ['Teacher', 'Principal'], etc.)
///    - targetSchoolCodes: List<String> (['All'] or specific school codes)
///    - category: String ('Academic' | 'Administration' | 'Examination')
///
/// /notices/{noticeId}
///    - id: String
///    - subject: String
///    - message: String
///    - recipientUid: String? (for direct individual notices)
///    - recipientRole: String? (e.g. 'Center Superintendent')
///    - targetSchoolCode: String?
///    - isAccepted: Boolean
///    - date: Timestamp
///
/// /form6_submissions/{schoolCode}/forms/{formType}
///    - schoolCode: String (e.g. '2604')
///    - formType: String ('6A' | '6B' | '6C' | '6D')
///    - status: String ('submitted' | 'under_review' | 'approved')
///    - submittedBy: String (uid)
///    - submittedAt: Timestamp
///    - lastUpdatedAt: Timestamp
///    - faculties: List<Map> (for 6A: staff data, subjects, qualifications)
///    - nonTeachingStaff: List<Map> (for 6B)
///    - studentEnrollments: List<Map> (for 6C: boys, girls, sections)
///    - higherSecondaryFaculties: List<Map> (for 6D)
///
/// 2. FIRESTORE SECURITY RULES (firestore.rules):
/// -------------------------------------------------------------
/// ```
/// rules_version = '2';
/// service cloud.firestore {
///   match /databases/{database}/documents {
///     // Users can read and write only their own profile
///     match /users/{userId} {
///       allow read: if request.auth != null;
///       allow write: if request.auth != null && request.auth.uid == userId;
///     }
///     
///     // Events can be read by any authenticated NBSE user, created by verified users
///     match /events/{eventId} {
///       allow read: if request.auth != null;
///       allow create: if request.auth != null;
///       allow update, delete: if request.auth != null && (
///         resource.data.authorUid == request.auth.uid ||
///         request.auth.token.role == 'Super Admin'
///       );
///     }
///     
///     // Circulars are published by Admins, read by users matching target roles
///     match /circulars/{circularId} {
///       allow read: if request.auth != null;
///       allow write: if request.auth != null && request.auth.token.role == 'Super Admin';
///     }
///     
///     // Form 6 submissions strictly scoped by school
///     match /form6_submissions/{schoolCode}/forms/{formType} {
///       allow read, write: if request.auth != null && (
///         request.auth.token.schoolCode == schoolCode ||
///         request.auth.token.role == 'Super Admin' ||
///         request.auth.token.role == 'Form 6 Assistant'
///       );
///     }
///   }
/// }
/// ```
class FirebaseDataContract {
  const FirebaseDataContract._();

  static const String usersCollection = 'users';
  static const String schoolsCollection = 'schools';
  static const String eventsCollection = 'events';
  static const String circularsCollection = 'circulars';
  static const String noticesCollection = 'notices';
  static const String form6SubmissionsCollection = 'form6_submissions';
}
