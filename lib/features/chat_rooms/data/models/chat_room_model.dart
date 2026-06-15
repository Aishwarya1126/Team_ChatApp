import '../../domain/entities/chat_room_entity.dart';

class ChatRoomModel extends ChatRoomEntity {
  const ChatRoomModel({
    required super.id,
    required super.name,
    required super.description,
    required super.iconEmoji,
    required super.memberCount,
    super.lastMessage,
    super.lastMessageTime,
    super.unreadCount,
    super.onlineUserIds,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      iconEmoji: json['iconEmoji'] as String? ?? '💬',
      memberCount: json['memberCount'] as int? ?? 0,
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.parse(json['lastMessageTime'] as String)
          : null,
      unreadCount: json['unreadCount'] as int? ?? 0,
      onlineUserIds: (json['onlineUserIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconEmoji': iconEmoji,
      'memberCount': memberCount,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'unreadCount': unreadCount,
      'onlineUserIds': onlineUserIds,
    };
  }

  factory ChatRoomModel.fromEntity(ChatRoomEntity entity) {
    return ChatRoomModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      iconEmoji: entity.iconEmoji,
      memberCount: entity.memberCount,
      lastMessage: entity.lastMessage,
      lastMessageTime: entity.lastMessageTime,
      unreadCount: entity.unreadCount,
      onlineUserIds: entity.onlineUserIds,
    );
  }
}
