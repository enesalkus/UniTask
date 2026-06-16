import 'package:equatable/equatable.dart';

class MessageModel extends Equatable {
  final String id;
  final String jobId;
  final String senderId;
  final String text;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.jobId,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, jobId, senderId, text, createdAt];
}
