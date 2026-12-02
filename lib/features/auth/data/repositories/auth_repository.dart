import '../models/user_model.dart';

/// Contract for authentication operations.
abstract class AuthRepository {
  Future<UserModel> login({required String email, required String password});
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

/// Mock implementation for rapid prototyping and offline development.
class MockAuthRepository implements AuthRepository {
  @override
  Future<UserModel> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return UserModel(
      id: 'user_001',
      name: email.split('@').first,
      email: email,
      role: 'Student',
    );
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    return const UserModel(
      id: 'user_001',
      name: 'Sample User',
      email: 'student@nbse.org',
      role: 'Student',
    );
  }
}
