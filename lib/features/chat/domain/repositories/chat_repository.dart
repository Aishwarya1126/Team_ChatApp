import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<List<MessageEntity>> getMessageHistory(String roomId);
  Future<void> sendMessage(MessageEntity message);
  Future<void> cacheMessages(String roomId, List<MessageEntity> messages);
  Future<List<MessageEntity>> getCachedMessages(String roomId);
}
