import '../entities/chat_room_entity.dart';

abstract class ChatRoomsRepository {
  Future<List<ChatRoomEntity>> getChatRooms();
  Future<ChatRoomEntity> getChatRoom(String id);
}
