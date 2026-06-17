import 'package:flutter_test/flutter_test.dart';
import 'package:unitask/core/database/mock_database.dart';
import 'package:unitask/features/jobs/domain/models/job_model.dart';
import 'package:unitask/features/jobs/data/mock_job_repository.dart';
import 'package:unitask/features/authentication/domain/models/user_model.dart';

void main() {
  test(
    'Completing job transfers wallet balance and updates trust score',
    () async {
      final db = MockDatabase();
      final repo = MockJobRepository(db);

      final requester = const UserModel(
        id: 'r1',
        fullName: 'R',
        email: 'r@st.amu.edu.pl',
        isVerified: true,
        walletBalance: 100,
      );
      final provider = const UserModel(
        id: 'p1',
        fullName: 'P',
        email: 'p@st.amu.edu.pl',
        isVerified: true,
        walletBalance: 10,
      );

      db.users[requester.id] = requester;
      db.users[provider.id] = provider;

      final job = await repo.createJob('Test Job', 'Test', 20, requester.id);
      await repo.updateJobStatus(
        job.id,
        JobStatus.inProgress,
        providerId: provider.id,
      );

      await repo.completeJob(job.id, 4, 5, 'Good job');

      final updatedRequester = db.users[requester.id] as UserModel;
      final updatedProvider = db.users[provider.id] as UserModel;

      expect(updatedRequester.walletBalance, 80.0);
      expect(updatedProvider.walletBalance, 30.0);
      expect(updatedRequester.trustScore, 4.0);
      expect(updatedProvider.trustScore, 5.0);
    },
  );
}
