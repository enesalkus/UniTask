import 'package:uuid/uuid.dart';
import '../../../../core/database/mock_database.dart';
import '../domain/models/user_model.dart';
import '../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final MockDatabase _db;
  final _uuid = const Uuid();
  UserModel? _currentUser;

  MockAuthRepository(this._db);

  @override
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network

    try {
      final user = _db.users.values.cast<UserModel>().firstWhere(
        (user) => user.email == email,
      );
      _currentUser = user;
      return user;
    } catch (e) {
      throw Exception('User not found. Please register.');
    }
  }

  @override
  Future<UserModel> loginWithOAuthCode(String code) async {
    await Future.delayed(
      const Duration(seconds: 1),
    ); // Simulate network / PKCE exchange

    // Simulate OAuth provider returning user info
    String email = 'student_${code.hashCode.abs() % 1000}@student.edu.pl';
    String fullName = 'OAuth Student';

    if (code.startsWith('mock_auth_code_')) {
      final suffix = code.substring('mock_auth_code_'.length);
      final lastUnderscore = suffix.lastIndexOf('_');
      if (lastUnderscore != -1) {
        final possibleEmail = suffix.substring(0, lastUnderscore);
        if (possibleEmail.contains('@')) {
          email = possibleEmail;
        }
      }
    }

    // Restore shortcuts mapping for tests/demo
    if (code == 'mock_auth_code_admin') email = 'admin@put.edu.pl';
    if (code == 'mock_auth_code_requester') email = 'requester@st.amu.edu.pl';
    if (code == 'mock_auth_code_provider') {
      email = 'provider@student.put.poznan.pl';
    }

    try {
      final user = _db.users.values.cast<UserModel>().firstWhere(
        (user) => user.email == email,
      );
      _currentUser = user;
      return user;
    } catch (e) {
      // Implicit registration via OAuth
      final newUser = UserModel(
        id: _uuid.v4(),
        fullName: fullName,
        email: email,
        isVerified: true,
        walletBalance: 100.0,
        skills: const [],
        trustScore: 0.0,
      );
      _db.users[newUser.id] = newUser;
      _currentUser = newUser;
      return newUser;
    }
  }

  @override
  Future<UserModel> register(
    String fullName,
    String email,
    String password,
    bool acceptedToS,
  ) async {
    await Future.delayed(const Duration(seconds: 1));

    if (!acceptedToS) {
      throw Exception('You must accept the Terms of Service.');
    }

    // .edu.pl or .merito.pl validation rule
    if (!email.endsWith('.edu.pl') && !email.endsWith('.merito.pl')) {
      throw Exception(
        'Only valid university emails (.edu.pl or .merito.pl) are allowed.',
      );
    }

    if (_db.users.values.cast<UserModel>().any((user) => user.email == email)) {
      throw Exception('Email already in use.');
    }

    final newUser = UserModel(
      id: _uuid.v4(),
      fullName: fullName,
      email: email,
      isVerified: true, // Simulated as verified
      walletBalance: 100.0, // Initial simulated balance
      skills: const [],
      trustScore: 0.0,
    );

    _db.users[newUser.id] = newUser;
    _currentUser = newUser;

    return newUser;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    return _currentUser;
  }
}
