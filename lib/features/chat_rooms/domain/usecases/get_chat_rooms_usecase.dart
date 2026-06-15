import '../entities/chat_room_entity.dart';
import '../repositories/chat_rooms_repository.dart';

class GetChatRoomsUseCase {
  final ChatRoomsRepository _repository;

  const GetChatRoomsUseCase(this._repository);

  Future<List<ChatRoomEntity>> call() {
    return _repository.getChatRooms();
  }
}
