import 'package:equatable/equatable.dart';

enum JobStatus { open, inProgress, completed }

class JobModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final double reward;
  final DateTime createdAt;
  final JobStatus status;
  final String requesterId;
  final String? providerId;

  const JobModel({
    required this.id,
    required this.title,
    required this.description,
    required this.reward,
    required this.createdAt,
    this.status = JobStatus.open,
    required this.requesterId,
    this.providerId,
  });

  JobModel copyWith({
    String? id,
    String? title,
    String? description,
    double? reward,
    DateTime? createdAt,
    JobStatus? status,
    String? requesterId,
    String? providerId,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reward: reward ?? this.reward,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      requesterId: requesterId ?? this.requesterId,
      providerId: providerId ?? this.providerId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    reward,
    createdAt,
    status,
    requesterId,
    providerId,
  ];
}
