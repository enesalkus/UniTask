import '../models/job_model.dart';

abstract class JobRepository {
  Future<List<JobModel>> getJobs();
  Future<JobModel> createJob(
    String title,
    String description,
    double reward,
    String requesterId,
  );
  Future<void> updateJobStatus(
    String jobId,
    JobStatus newStatus, {
    String? providerId,
  });
  Future<void> completeJob(
    String jobId,
    int ratingForRequester,
    int ratingForProvider,
    String comment,
  );
}
