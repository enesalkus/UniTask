import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/mock_database.dart';
import '../../domain/models/message_model.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

class ChatNotifier extends Notifier<List<MessageModel>> {
  final String jobId;
  ChatNotifier(this.jobId);

  @override
  List<MessageModel> build() {
    final db = ref.watch(mockDatabaseProvider);
    final list = db.messages.values
        .cast<MessageModel>()
        .where((m) => m.jobId == jobId)
        .toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  void sendMessage(String text, String senderId) {
    final db = ref.read(mockDatabaseProvider);
    final msg = MessageModel(
      id: const Uuid().v4(),
      jobId: jobId,
      senderId: senderId,
      text: text,
      createdAt: DateTime.now(),
    );

    db.messages[msg.id] = msg;
    state = [...state, msg];
  }
}

final chatProvider =
    NotifierProvider.family<ChatNotifier, List<MessageModel>, String>(
      ChatNotifier.new,
    );

class ChatScreen extends ConsumerStatefulWidget {
  final String jobId;
  const ChatScreen({super.key, required this.jobId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _textController = TextEditingController();

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;

    final user = ref.read(authProvider).value;
    if (user == null) return;

    ref
        .read(chatProvider(widget.jobId).notifier)
        .sendMessage(_textController.text.trim(), user.id);
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider(widget.jobId));
    final currentUser = ref.watch(authProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Job Chat')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == currentUser?.id;
                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe
                              ? const Color(0xFF0056D2)
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          msg.text,
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send, color: Color(0xFF0056D2)),
                      onPressed: _sendMessage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
