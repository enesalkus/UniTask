import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> login(String email, String password);
  Future<UserModel> loginWithOAuthCode(String code);
  Future<UserModel> register(
    String fullName,
    String email,
    String password,
    bool acceptedToS,
  );
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}
