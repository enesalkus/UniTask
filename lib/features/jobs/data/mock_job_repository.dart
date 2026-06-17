import 'package:uuid/uuid.dart';
import '../../../../core/database/mock_database.dart';
import '../domain/models/job_model.dart';
import '../domain/repositories/job_repository.dart';
import '../../authentication/domain/models/user_model.dart';

class MockJobRepository implements JobRepository {
  final MockDatabase _db;
  final _uuid = const Uuid();

  MockJobRepository(this._db);

  @override
  Future<List<JobModel>> getJobs() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _db.jobs.values.cast<JobModel>().toList();
  }

  @override
  Future<JobModel> createJob(
    String title,
    String description,
    double reward,
    String requesterId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final job = JobModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      reward: reward,
      createdAt: DateTime.now(),
      requesterId: requesterId,
    );
    _db.jobs[job.id] = job;
    return job;
  }

  @override
  Future<void> updateJobStatus(
    String jobId,
    JobStatus newStatus, {
    String? providerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final job = _db.jobs[jobId] as JobModel;
    final updatedJob = job.copyWith(
      status: newStatus,
      providerId: providerId ?? job.providerId,
    );
    _db.jobs[jobId] = updatedJob;
  }

  @override
  Future<void> completeJob(
    String jobId,
    int ratingForRequester,
    int ratingForProvider,
    String comment,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final job = _db.jobs[jobId] as JobModel;

    if (job.status == JobStatus.completed) return; // Zaten tamamlanmış

    // 1. İş durumunu güncelle
    final updatedJob = job.copyWith(status: JobStatus.completed);
    _db.jobs[jobId] = updatedJob;

    // 2. Cüzdan transferini simüle et
    final requester = _db.users[job.requesterId] as UserModel;
    final provider = _db.users[job.providerId!] as UserModel;

    final updatedRequester = requester.copyWith(
      walletBalance: requester.walletBalance - job.reward,
    );
    final updatedProvider = provider.copyWith(
      walletBalance: provider.walletBalance + job.reward,
    );

    // 3. Trust Score güncelleme simülasyonu
    double newRequesterScore = requester.trustScore == 0
        ? ratingForRequester.toDouble()
        : (requester.trustScore + ratingForRequester) / 2;
    double newProviderScore = provider.trustScore == 0
        ? ratingForProvider.toDouble()
        : (provider.trustScore + ratingForProvider) / 2;

    _db.users[requester.id] = updatedRequester.copyWith(
      trustScore: newRequesterScore,
    );
    _db.users[provider.id] = updatedProvider.copyWith(
      trustScore: newProviderScore,
    );
  }
}
