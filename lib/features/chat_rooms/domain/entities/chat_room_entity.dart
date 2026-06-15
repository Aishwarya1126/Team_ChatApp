import 'package:equatable/equatable.dart';

class ChatRoomEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String iconEmoji;
  final int memberCount;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final List<String> onlineUserIds;

  const ChatRoomEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.iconEmoji,
    required this.memberCount,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.onlineUserIds = const [],
  });

  ChatRoomEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? iconEmoji,
    int? memberCount,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    List<String>? onlineUserIds,
  }) {
    return ChatRoomEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconEmoji: iconEmoji ?? this.iconEmoji,
      memberCount: memberCount ?? this.memberCount,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      onlineUserIds: onlineUserIds ?? this.onlineUserIds,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        iconEmoji,
        memberCount,
        lastMessage,
        lastMessageTime,
        unreadCount,
        onlineUserIds,
      ];
}
