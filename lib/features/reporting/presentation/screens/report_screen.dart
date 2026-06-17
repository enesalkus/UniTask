import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/mock_database.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

class ReportScreen extends ConsumerStatefulWidget {
  final String targetId;
  const ReportScreen({super.key, required this.targetId});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _descController = TextEditingController();
  String? _selectedCategory;
  final _categories = ['Fraud', 'Inappropriate Content', 'Unpaid Job'];

  void _submitReport() {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    final db = ref.read(mockDatabaseProvider);
    final user = ref.read(authProvider).value;

    final report = {
      'id': const Uuid().v4(),
      'reporterId': user?.id,
      'targetId': widget.targetId,
      'category': _selectedCategory,
      'description': _descController.text,
      'createdAt': DateTime.now(),
    };

    db.reports[report['id'] as String] = report;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted. Admin will review.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Issue')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  hint: const Text('Select Category'),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: _submitReport,
                  child: const Text('Submit Report'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
