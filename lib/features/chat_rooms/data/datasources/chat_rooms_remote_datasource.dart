import '../models/chat_room_model.dart';

abstract class ChatRoomsRemoteDataSource {
  Future<List<ChatRoomModel>> getChatRooms();
}

class ChatRoomsRemoteDataSourceImpl implements ChatRoomsRemoteDataSource {
  List<ChatRoomModel> _buildRooms() {
    final now = DateTime.now();
    return [
      ChatRoomModel(
        id: 'general',
        name: 'General',
        description: 'Company-wide announcements and discussions',
        iconEmoji: '💬',
        memberCount: 24,
        lastMessage: 'Hey everyone, check out the new update!',
        lastMessageTime: now.subtract(const Duration(minutes: 5)),
        unreadCount: 3,
        onlineUserIds: const ['1', '2', '3'],
      ),
      ChatRoomModel(
        id: 'engineering',
        name: 'Engineering',
        description: 'Technical discussions and code reviews',
        iconEmoji: '⚙️',
        memberCount: 12,
        lastMessage: 'PR #42 is ready for review',
        lastMessageTime: now.subtract(const Duration(minutes: 15)),
        unreadCount: 1,
        onlineUserIds: const ['1', '4'],
      ),
      ChatRoomModel(
        id: 'design',
        name: 'Design',
        description: 'UI/UX design collaboration',
        iconEmoji: '🎨',
        memberCount: 8,
        lastMessage: 'New Figma prototypes shared!',
        lastMessageTime: now.subtract(const Duration(hours: 1)),
        unreadCount: 0,
        onlineUserIds: const ['2', '5'],
      ),
      ChatRoomModel(
        id: 'marketing',
        name: 'Marketing',
        description: 'Campaigns, content & growth',
        iconEmoji: '📢',
        memberCount: 10,
        lastMessage: 'Q3 campaign is live 🚀',
        lastMessageTime: now.subtract(const Duration(hours: 3)),
        unreadCount: 5,
        onlineUserIds: const ['3'],
      ),
      ChatRoomModel(
        id: 'random',
        name: 'Random',
        description: 'Off-topic fun and water cooler chat',
        iconEmoji: '🎲',
        memberCount: 20,
        lastMessage: 'Lunch anyone?',
        lastMessageTime: now.subtract(const Duration(hours: 2)),
        unreadCount: 0,
        onlineUserIds: const ['1', '2', '3', '4', '5'],
      ),
      ChatRoomModel(
        id: 'product',
        name: 'Product',
        description: 'Roadmap, features and sprint planning',
        iconEmoji: '📋',
        memberCount: 15,
        lastMessage: 'Sprint 12 planning tomorrow at 10am',
        lastMessageTime: now.subtract(const Duration(hours: 4)),
        unreadCount: 2,
        onlineUserIds: const ['2', '4'],
      ),
    ];
  }

  @override
  Future<List<ChatRoomModel>> getChatRooms() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _buildRooms();
  }
}
