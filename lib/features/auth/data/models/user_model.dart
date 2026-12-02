import 'dart:typed_data';

/// User domain entity representing the authenticated NBSE user profile.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String phone;
  final String gender;
  final String school;
  final String schoolCode;
  final String district;
  final bool isVerified;
  final Uint8List? photoBytes;
  final String? photoPath;
  final String experience;
  final String qualification;
  final List<String> subjectsTeaching;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '+91 9905904351',
    this.gender = 'Female',
    this.school = 'NBSE Affiliated School',
    this.schoolCode = '2604',
    this.district = 'Kohima',
    this.isVerified = false,
    this.photoBytes,
    this.photoPath,
    this.experience = '',
    this.qualification = '',
    this.subjectsTeaching = const [],
  });

  String get schoolWithCode {
    if (school.contains(schoolCode)) return school;
    return '$schoolCode - $school';
  }

  String get displayRole {
    if (role == 'Center Superintendent (Special Case)') {
      return 'Center Superintendent';
    }
    if (role == 'Headmaster') {
      return 'Principal / HM';
    }
    return role;
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? phone,
    String? gender,
    String? school,
    String? schoolCode,
    String? district,
    bool? isVerified,
    Uint8List? photoBytes,
    String? photoPath,
    String? experience,
    String? qualification,
    List<String>? subjectsTeaching,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      school: school ?? this.school,
      schoolCode: schoolCode ?? this.schoolCode,
      district: district ?? this.district,
      isVerified: isVerified ?? this.isVerified,
      photoBytes: photoBytes ?? this.photoBytes,
      photoPath: photoPath ?? this.photoPath,
      experience: experience ?? this.experience,
      qualification: qualification ?? this.qualification,
      subjectsTeaching: subjectsTeaching ?? this.subjectsTeaching,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'Teacher',
      phone: json['phone'] as String? ?? '+91 9905904351',
      gender: json['gender'] as String? ?? 'Female',
      school: json['school'] as String? ?? 'NBSE Affiliated School',
      schoolCode: json['schoolCode'] as String? ?? '2604',
      district: json['district'] as String? ?? 'Kohima',
      isVerified: json['isVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'gender': gender,
      'school': school,
      'schoolCode': schoolCode,
      'district': district,
      'isVerified': isVerified,
    };
  }
}
