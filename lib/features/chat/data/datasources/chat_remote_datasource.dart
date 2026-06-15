import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/message_entity.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<MessageModel>> getMessageHistory(
      String roomId, String currentUserId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {

  static const List<String> _senderNames = [
    'Aishwarya',
    'Rakshitha',
    'Supriya',
  ];

  static const List<String> _sampleMessages = [
    'Hey everyone! How is it going?',
    'Working on the new feature, almost done!',
    'Can someone review my PR? #42',
    'Meeting in 10 minutes, dont forget!',
    'Just pushed the hotfix to production.',
    'Great work on the last sprint everyone!',
    'Has anyone seen the new design mockups?',
    'Ill be a bit late today, stuck in traffic',
    'The tests are all passing now 🎉',
    'Lunch at 1pm, who is in?',
    'I updated the docs, please take a look.',
    'Good morning team! Ready for another great day?',
  ];

  ChatRemoteDataSourceImpl();

  @override
  Future<List<MessageModel>> getMessageHistory(
      String roomId, String currentUserId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final now = DateTime.now();
      final messages = <MessageModel>[];

      for (int i = 0; i < AppConstants.messagePageSize; i++) {
        final senderIndex = i % _senderNames.length;
        final senderId = (senderIndex + 1).toString();
        final isMe = senderId == currentUserId;
        messages.add(MessageModel(
          id: 'hist_${roomId}_$i',
          roomId: roomId,
          senderId: senderId,
          senderName: _senderNames[senderIndex],
          senderAvatar:
              'https://ui-avatars.com/api/?name=${_senderNames[senderIndex]}&background=6C63FF&color=fff',
          content: _sampleMessages[i % _sampleMessages.length],
          timestamp:
              now.subtract(Duration(minutes: (AppConstants.messagePageSize - i) * 3)),
          status: MessageStatus.read,
          isMe: isMe,
        ));
      }
      return messages;
    } catch (e) {
      throw ServerException('Network error: $e');
    }
  }
}
