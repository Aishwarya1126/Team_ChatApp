import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String username, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  static const List<Map<String, dynamic>> _dummyUsers = [
    {'id': '1', 'username': 'aishwarya', 'email': 'aishwarya@teamchat.io', 'password': 'password123'},
    {'id': '2', 'username': 'rakshitha', 'email': 'rakshitha@teamchat.io', 'password': 'password123'},
    {'id': '3', 'username': 'supriya', 'email': 'supriya@teamchat.io', 'password': 'password123'},
  ];

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<UserModel> login(String username, String password) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final user = _dummyUsers.where(
        (u) => u['username'] == username.toLowerCase() && u['password'] == password,
      ).firstOrNull;

      if (user == null) {
        throw const AuthException('Invalid username or password');
      }

      final response = await _dio.get(
        '${AppConstants.baseUrl}/users/${user['id']}',
      );

      if (response.statusCode == 200) {
        return UserModel(
          id: user['id'] as String,
          username: user['username'] as String,
          email: user['email'] as String,
          avatarUrl:
              'https://ui-avatars.com/api/?name=${user['username']}&background=6C63FF&color=fff&size=128',
          isOnline: true,
        );
      } else {
        throw ServerException('Server error: ${response.statusCode}');
      }
    } on AuthException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }
}
