import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/message_model.dart';

abstract class ChatLocalDataSource {
  Future<List<MessageModel>> getCachedMessages(String roomId, {String? currentUserId});
  Future<void> cacheMessages(String roomId, List<MessageModel> messages);
  Future<void> addCachedMessage(String roomId, MessageModel message);
}

class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  const ChatLocalDataSourceImpl();

  String _key(String roomId) => '${AppConstants.cachedMessagesPrefix}$roomId';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<List<MessageModel>> getCachedMessages(String roomId, {String? currentUserId}) async {
    try {
      final prefs = await _prefs;
      final jsonStr = prefs.getString(_key(roomId));
      if (jsonStr == null) return [];
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => MessageModel.fromJson(
                e as Map<String, dynamic>,
                currentUserId: currentUserId,
              ))
          .toList();
    } catch (e) {
      throw CacheException('Failed to get cached messages: $e');
    }
  }

  @override
  Future<void> cacheMessages(
      String roomId, List<MessageModel> messages) async {
    try {
      final prefs = await _prefs;
      final jsonStr = jsonEncode(messages.map((m) => m.toJson()).toList());
      await prefs.setString(_key(roomId), jsonStr);
    } catch (e) {
      throw CacheException('Failed to cache messages: $e');
    }
  }

  @override
  Future<void> addCachedMessage(String roomId, MessageModel message) async {
    try {
      final existing = await getCachedMessages(roomId);
      final updated = [...existing, message];
      final trimmed = updated.length > 100
          ? updated.sublist(updated.length - 100)
          : updated;
      await cacheMessages(roomId, trimmed);
    } catch (e) {
      throw CacheException('Failed to add cached message: $e');
    }
  }
}
