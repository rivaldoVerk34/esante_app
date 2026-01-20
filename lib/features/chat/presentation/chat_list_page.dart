import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sante_afrique/features/chat/domain/chat_models.dart';

class ChatListPage extends StatefulWidget {
  final String currentUserId;
  const ChatListPage({super.key, required this.currentUserId});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  List<ChatRoom> _chatRooms = [];

  @override
  void initState() {
    super.initState();
    _loadChatRooms();
  }

  Future<void> _loadChatRooms() async {
    // Ici on génère une room par défaut si aucune
    if (_chatRooms.isEmpty) {
      final room = ChatRoom(
        id: 'room_${widget.currentUserId}',
        participants: [widget.currentUserId],
      );
      setState(() => _chatRooms.add(room));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Chats')),
      body: ListView.builder(
        itemCount: _chatRooms.length,
        itemBuilder: (context, index) {
          final room = _chatRooms[index];
          return ListTile(
            title: Text('Chat Room ${room.id}'),
            subtitle: Text('Participants: ${room.participants.join(', ')}'),
            leading: const CircleAvatar(child: Icon(Icons.chat)),
            onTap: () => context.go('/chat/${room.id}'),
          );
        },
      ),
    );
  }
}
