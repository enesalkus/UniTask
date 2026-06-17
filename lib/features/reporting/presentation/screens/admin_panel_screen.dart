import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/mock_database.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../jobs/domain/models/job_model.dart';
import '../../../jobs/presentation/providers/job_provider.dart';

final adminReportsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final db = ref.watch(mockDatabaseProvider);
  return db.reports.values.cast<Map<String, dynamic>>().toList();
});

class AdminPanelScreen extends ConsumerWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(adminReportsProvider);
    final db = ref.watch(mockDatabaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Control Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Card(
                  color: Color(0xFF0056D2),
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Statistics',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Welcome Admin. Here you can monitor flagged reports and maintain platform safety.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Flagged Reports (${reports.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: reports.isEmpty
                      ? const Center(child: Text('No reports filed yet.'))
                      : ListView.builder(
                          itemCount: reports.length,
                          itemBuilder: (context, index) {
                            final report = reports[index];
                            final targetId = report['targetId'] as String;
                            final reporterId = report['reporterId'] as String?;

                            // Find target job details if it's a job
                            final job = db.jobs[targetId] as JobModel?;
                            final targetName = job != null
                                ? 'Job: "${job.title}"'
                                : 'User ID: $targetId';
                            final reporter = db.users[reporterId] != null
                                ? db.users[reporterId].fullName
                                : 'Unknown';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red[100],
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            report['category'] as String,
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Reported by: $reporter',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Target: $targetName',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      report['description'] as String,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.green,
                                          ),
                                          onPressed: () {
                                            // Resolve (dismiss) report
                                            ref
                                                .read(mockDatabaseProvider)
                                                .reports
                                                .remove(report['id']);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Report dismissed.',
                                                ),
                                              ),
                                            );
                                            // Trigger UI rebuild
                                            ref.invalidate(
                                              adminReportsProvider,
                                            );
                                          },
                                          child: const Text('Dismiss'),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          onPressed: () {
                                            // Take action (remove target)
                                            if (job != null) {
                                              db.jobs.remove(job.id);
                                              ref.invalidate(jobsProvider);
                                            }
                                            db.reports.remove(report['id']);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Action taken: Target removed.',
                                                ),
                                              ),
                                            );
                                            // Trigger UI rebuild
                                            ref.invalidate(
                                              adminReportsProvider,
                                            );
                                          },
                                          child: const Text('Remove Content'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
