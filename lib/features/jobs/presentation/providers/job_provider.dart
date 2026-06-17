import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/mock_database.dart';
import '../../domain/models/job_model.dart';
import '../../domain/repositories/job_repository.dart';
import '../../data/mock_job_repository.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final db = ref.watch(mockDatabaseProvider);
  return MockJobRepository(db);
});

class JobsNotifier extends AsyncNotifier<List<JobModel>> {
  @override
  FutureOr<List<JobModel>> build() async {
    return _fetchJobs();
  }

  Future<List<JobModel>> _fetchJobs() async {
    final repository = ref.read(jobRepositoryProvider);
    final jobs = await repository.getJobs();
    jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return jobs;
  }

  Future<void> fetchJobs() async {
    state = const AsyncValue.loading();
    try {
      final jobs = await _fetchJobs();
      state = AsyncValue.data(jobs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createJob(
    String title,
    String description,
    double reward,
    String requesterId,
  ) async {
    final repository = ref.read(jobRepositoryProvider);
    await repository.createJob(title, description, reward, requesterId);
    await fetchJobs();
  }

  Future<void> updateJobStatus(
    String jobId,
    JobStatus newStatus, {
    String? providerId,
  }) async {
    final repository = ref.read(jobRepositoryProvider);
    await repository.updateJobStatus(jobId, newStatus, providerId: providerId);
    await fetchJobs();
  }

  Future<void> completeJob(
    String jobId,
    int ratingForRequester,
    int ratingForProvider,
    String comment,
  ) async {
    final repository = ref.read(jobRepositoryProvider);
    await repository.completeJob(
      jobId,
      ratingForRequester,
      ratingForProvider,
      comment,
    );
    await fetchJobs();
  }
}

final jobsProvider = AsyncNotifierProvider<JobsNotifier, List<JobModel>>(() {
  return JobsNotifier();
});
