import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/api/api_error.dart';
import '../domain/auth_user.dart';

class AuthRepository {
  AuthRepository({
    GoogleSignIn? googleSignIn,
    FlutterSecureStorage? secureStorage,
    Dio? httpClient,
  })  : _googleSignIn = googleSignIn ?? GoogleSignIn(scopes: ['email']),
        _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _client =
            httpClient ?? Dio(BaseOptions(baseUrl: _apiBaseUrl, responseType: ResponseType.json));

  final GoogleSignIn _googleSignIn;
  final FlutterSecureStorage _secureStorage;
  final Dio _client;

  static const String _jwtKey = 'auth_jwt';
  static const String _userKey = 'auth_user';
  static const String _apiBaseUrl = 'https://your-backend-url.com';

  Future<AuthUser?> restoreSession() async {
    final jwt = await _secureStorage.read(key: _jwtKey);
    final userJson = await _secureStorage.read(key: _userKey);

    if (jwt == null || userJson == null) {
      return null;
    }

    final Map<String, dynamic> userMap =
        jsonDecode(userJson) as Map<String, dynamic>;
    return AuthUser.fromJson(userMap, jwt);
  }

  Future<void> clearSession() async {
    await _secureStorage.delete(key: _jwtKey);
    await _secureStorage.delete(key: _userKey);
  }

  Future<AuthUser> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Sign-in aborted');
    }

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw Exception('Missing Google ID token');
    }

    try {
      final response = await _client.post<Map<String, dynamic>>(
        '/auth/google',
        data: <String, dynamic>{
          'idToken': idToken,
        },
        options: Options(
          headers: const <String, String>{
            'Content-Type': 'application/json',
          },
        ),
      );

      final Map<String, dynamic> json =
          response.data ?? <String, dynamic>{};
      final String jwt = json['jwt'] as String;
      final Map<String, dynamic> userJson =
          json['user'] as Map<String, dynamic>;

      final user = AuthUser.fromJson(userJson, jwt);

      await _secureStorage.write(key: _jwtKey, value: jwt);
      await _secureStorage.write(key: _userKey, value: jsonEncode(userJson));

      return user;
    } on DioException catch (e) {
      throw ApiError.fromDioError(e);
    }
  }
}
