import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/repositories/chat_rooms_repository.dart';
import '../../domain/usecases/get_chat_rooms_usecase.dart';
import '../../data/datasources/chat_rooms_remote_datasource.dart';
import '../../data/repositories/chat_rooms_repository_impl.dart';
import '../../../../core/errors/failures.dart';

class ChatRoomsState extends Equatable {
  final List<ChatRoomEntity> rooms;
  final bool isLoading;
  final String? errorMessage;

  const ChatRoomsState({
    this.rooms = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ChatRoomsState copyWith({
    List<ChatRoomEntity>? rooms,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatRoomsState(
      rooms: rooms ?? this.rooms,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [rooms, isLoading, errorMessage];
}

class ChatRoomsViewModel extends StateNotifier<ChatRoomsState> {
  final GetChatRoomsUseCase _getChatRoomsUseCase;

  ChatRoomsViewModel(this._getChatRoomsUseCase)
      : super(const ChatRoomsState()) {
    loadRooms();
  }

  Future<void> loadRooms() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final rooms = await _getChatRoomsUseCase();
      state = state.copyWith(rooms: rooms, isLoading: false);
    } on ServerFailure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load rooms. Please try again.',
      );
    }
  }

  void updateRoomLastMessage(String roomId, String message) {
    final updatedRooms = state.rooms.map((room) {
      if (room.id == roomId) {
        return room.copyWith(
          lastMessage: message,
          lastMessageTime: DateTime.now(),
        );
      }
      return room;
    }).toList();
    state = state.copyWith(rooms: updatedRooms);
  }

  void markRoomAsRead(String roomId) {
    final updatedRooms = state.rooms.map((room) {
      if (room.id == roomId) {
        return room.copyWith(unreadCount: 0);
      }
      return room;
    }).toList();
    state = state.copyWith(rooms: updatedRooms);
  }
}

final chatRoomsRemoteDataSourceProvider =
    Provider<ChatRoomsRemoteDataSource>((ref) {
  return ChatRoomsRemoteDataSourceImpl();
});

final chatRoomsRepositoryProvider = Provider<ChatRoomsRepository>((ref) {
  return ChatRoomsRepositoryImpl(ref.watch(chatRoomsRemoteDataSourceProvider));
});

final getChatRoomsUseCaseProvider = Provider<GetChatRoomsUseCase>((ref) {
  return GetChatRoomsUseCase(ref.watch(chatRoomsRepositoryProvider));
});

final chatRoomsViewModelProvider =
    StateNotifierProvider<ChatRoomsViewModel, ChatRoomsState>((ref) {
  return ChatRoomsViewModel(ref.watch(getChatRoomsUseCaseProvider));
});
