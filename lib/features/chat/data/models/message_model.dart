import 'dart:convert';
import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.roomId,
    required super.senderId,
    required super.senderName,
    required super.senderAvatar,
    required super.content,
    required super.timestamp,
    super.status,
    super.type,
    super.isMe,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json,
      {String? currentUserId}) {
    final senderId = json['senderId']?.toString() ?? '';
    return MessageModel(
      id: json['id']?.toString() ?? '',
      roomId: json['roomId']?.toString() ?? '',
      senderId: senderId,
      senderName: json['senderName']?.toString() ?? 'Unknown',
      senderAvatar: json['senderAvatar']?.toString() ??
          'https://ui-avatars.com/api/?name=U&background=6C63FF&color=fff',
      content: json['content']?.toString() ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'].toString())
          : DateTime.now(),
      status: _parseStatus(json['status']?.toString()),
      type: _parseType(json['type']?.toString()),
      isMe: currentUserId != null && senderId == currentUserId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'type': type.name,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory MessageModel.fromJsonString(String jsonStr,
      {String? currentUserId}) {
    return MessageModel.fromJson(
      jsonDecode(jsonStr) as Map<String, dynamic>,
      currentUserId: currentUserId,
    );
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      roomId: entity.roomId,
      senderId: entity.senderId,
      senderName: entity.senderName,
      senderAvatar: entity.senderAvatar,
      content: entity.content,
      timestamp: entity.timestamp,
      status: entity.status,
      type: entity.type,
      isMe: entity.isMe,
    );
  }

  static MessageStatus _parseStatus(String? s) {
    switch (s) {
      case 'sending':
        return MessageStatus.sending;
      case 'delivered':
        return MessageStatus.delivered;
      case 'read':
        return MessageStatus.read;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }

  static MessageType _parseType(String? t) {
    switch (t) {
      case 'image':
        return MessageType.image;
      case 'file':
        return MessageType.file;
      case 'system':
        return MessageType.system;
      default:
        return MessageType.text;
    }
  }
}
