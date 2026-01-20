import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/chat_models.dart';
import '../../data/chat_repository.dart';

class ChatPage extends StatefulWidget {
  final String chatRoomId;
  final String currentUserId;
  final String currentUserName;

  const ChatPage({
    super.key,
    required this.chatRoomId,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatRepository _chatRepository = ChatRepository();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage({String? content, MessageType type = MessageType.text}) {
    if ((content ?? '').trim().isEmpty) return;

    final message = ChatMessage(
      id: const Uuid().v4(),
      senderId: widget.currentUserId,
      senderName: widget.currentUserName,
      content: content!,
      type: type,
      timestamp: Timestamp.now(),
    );

    _chatRepository.sendMessage(widget.chatRoomId, message);
    _messageController.clear();
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat"),
        backgroundColor: const Color(0xFF0A7E8B),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _chatRepository.getMessages(widget.chatRoomId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!;
                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == widget.currentUserId;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFF0A7E8B) : Colors.grey[300],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: message.type == MessageType.text
                            ? Text(
                                message.content,
                                style: TextStyle(
                                    color: isMe ? Colors.white : Colors.black),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  message.content,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image, color: Color(0xFF0A7E8B)),
                  onPressed: () {
                    // TODO: Intégrer image picker pour envoyer une image
                  },
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: "Écrire un message...",
                      border: InputBorder.none,
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) => _sendMessage(content: value),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF0A7E8B)),
                  onPressed: () =>
                      _sendMessage(content: _messageController.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
