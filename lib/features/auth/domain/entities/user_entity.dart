import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String username;
  final String email;
  final String avatarUrl;
  final bool isOnline;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.avatarUrl,
    this.isOnline = false,
  });

  UserEntity copyWith({
    String? id,
    String? username,
    String? email,
    String? avatarUrl,
    bool? isOnline,
  }) {
    return UserEntity(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  List<Object?> get props => [id, username, email, avatarUrl, isOnline];
}
