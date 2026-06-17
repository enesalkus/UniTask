import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/job_provider.dart';
import '../../domain/models/job_model.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

class JobDetailScreen extends ConsumerStatefulWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  bool _isLoading = false;

  Future<void> _applyForJob() async {
    final user = ref.read(authProvider).value;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(jobsProvider.notifier)
          .updateJobStatus(
            widget.jobId,
            JobStatus.inProgress,
            providerId: user.id,
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _completeJob() async {
    int ratingForRequester = 5;
    int ratingForProvider = 5;
    String comment = '';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Complete & Rate'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Rate Requester (1-5):'),
                Slider(
                  value: ratingForRequester.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: ratingForRequester.toString(),
                  onChanged: (v) =>
                      setDialogState(() => ratingForRequester = v.toInt()),
                ),
                const Text('Rate Provider (1-5):'),
                Slider(
                  value: ratingForProvider.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: ratingForProvider.toString(),
                  onChanged: (v) =>
                      setDialogState(() => ratingForProvider = v.toInt()),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Comment'),
                  onChanged: (v) => comment = v,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx, true);
                },
                child: const Text('Submit'),
              ),
            ],
          );
        },
      ),
    ).then((submitted) async {
      if (submitted == true) {
        setState(() => _isLoading = true);
        try {
          await ref
              .read(jobsProvider.notifier)
              .completeJob(
                widget.jobId,
                ratingForRequester,
                ratingForProvider,
                comment,
              );
          if (mounted) context.pop();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    final jobsAsync = ref.watch(jobsProvider);

    return jobsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) =>
          Scaffold(body: Center(child: Text('Error loading job details: $e'))),
      data: (jobs) {
        final job = jobs.firstWhere(
          (j) => j.id == widget.jobId,
          orElse: () => JobModel(
            id: widget.jobId,
            title: 'Job Not Found',
            description: 'This job may have been deleted.',
            reward: 0,
            requesterId: '',
            status: JobStatus.open,
            createdAt: DateTime.now(),
          ),
        );

        final isRequester = user?.id == job.requesterId;
        final isProvider = user?.id == job.providerId;

        return Scaffold(
          appBar: AppBar(
            title: Text(job.title),
            actions: [
              IconButton(
                icon: const Icon(Icons.report, color: Colors.red),
                onPressed: () => context.go('/jobs/${widget.jobId}/report'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Status: ${job.status.name.toUpperCase()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          job.description,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Reward: \$${job.reward.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 32),

                        if (job.status == JobStatus.open && !isRequester)
                          ElevatedButton(
                            onPressed: _isLoading ? null : _applyForJob,
                            child: _isLoading
                                ? const CircularProgressIndicator()
                                : const Text('Apply for Job'),
                          ),

                        if (job.status == JobStatus.inProgress &&
                            (isRequester || isProvider))
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            onPressed: _isLoading ? null : _completeJob,
                            child: _isLoading
                                ? const CircularProgressIndicator()
                                : const Text('Mark as Completed'),
                          ),

                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          onPressed: () {
                            context.go('/jobs/${widget.jobId}/chat');
                          },
                          child: const Text('Message'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
