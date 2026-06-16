import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/authentication/domain/models/user_model.dart';

class MockDatabase {
  // In-memory data store to simulate PostgreSQL / Backend
  final Map<String, dynamic> users = {};
  final Map<String, dynamic> jobs = {};
  final Map<String, dynamic> messages = {};
  final Map<String, dynamic> wallets = {};
  final Map<String, dynamic> reports = {};

  MockDatabase() {
    // Seed Users
    const admin = UserModel(
      id: 'admin-id',
      fullName: 'System Admin',
      email: 'admin@put.edu.pl',
      isAdmin: true,
      isVerified: true,
      walletBalance: 1000.0,
    );
    const requester = UserModel(
      id: 'requester-id',
      fullName: 'Ahmet Requester',
      email: 'requester@st.amu.edu.pl',
      isVerified: true,
      walletBalance: 500.0,
    );
    const provider = UserModel(
      id: 'provider-id',
      fullName: 'Mehmet Provider',
      email: 'provider@student.put.poznan.pl',
      isVerified: true,
      walletBalance: 50.0,
    );

    users[admin.id] = admin;
    users[requester.id] = requester;
    users[provider.id] = provider;
  }
}

final mockDatabaseProvider = Provider<MockDatabase>((ref) {
  return MockDatabase();
});
