import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/message_model.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remoteDataSource;
  final ChatLocalDataSource _localDataSource;
  final String _currentUserId;

  const ChatRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._currentUserId,
  );

  @override
  Future<List<MessageEntity>> getMessageHistory(String roomId) async {
    try {
      final remote =
          await _remoteDataSource.getMessageHistory(roomId, _currentUserId);

      // Load existing cache so we don't lose sent/received messages
      List<MessageModel> existing = [];
      try {
        existing = await _localDataSource.getCachedMessages(roomId, currentUserId: _currentUserId);
      } catch (_) {}

      // Merge: use remote as base, append any cached messages not in remote
      final remoteIds = remote.map((m) => m.id).toSet();
      final extraMessages = existing
          .where((m) => !remoteIds.contains(m.id))
          .toList();

      final merged = [...remote, ...extraMessages];
      merged.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final models = merged.map(MessageModel.fromEntity).toList();
      await _localDataSource.cacheMessages(roomId, models);
      return merged;
    } catch (_) {
      try {
        final cached = await _localDataSource.getCachedMessages(roomId, currentUserId: _currentUserId);
        return cached;
      } on CacheException catch (e) {
        throw CacheFailure(e.message);
      }
    }
  }

  @override
  Future<void> sendMessage(MessageEntity message) async {
    try {
      final model = MessageModel.fromEntity(message);
      await _localDataSource.addCachedMessage(message.roomId, model);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> cacheMessages(
      String roomId, List<MessageEntity> messages) async {
    try {
      final models = messages.map(MessageModel.fromEntity).toList();
      await _localDataSource.cacheMessages(roomId, models);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<List<MessageEntity>> getCachedMessages(String roomId) async {
    try {
      return await _localDataSource.getCachedMessages(roomId, currentUserId: _currentUserId);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }
}
