import '../../domain/entities/chat_room_entity.dart';
import '../../domain/repositories/chat_rooms_repository.dart';
import '../datasources/chat_rooms_remote_datasource.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';

class ChatRoomsRepositoryImpl implements ChatRoomsRepository {
  final ChatRoomsRemoteDataSource _remoteDataSource;

  const ChatRoomsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<ChatRoomEntity>> getChatRooms() async {
    try {
      return await _remoteDataSource.getChatRooms();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Future<ChatRoomEntity> getChatRoom(String id) async {
    try {
      final rooms = await _remoteDataSource.getChatRooms();
      return rooms.firstWhere((r) => r.id == id);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }
}
