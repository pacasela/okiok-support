import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_providers.dart';
import 'auth_models.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<LoginResult> login({required String email, required String password}) async {
    final data = await _api.post('/auth/login', data: {
      'email': email.trim(),
      'password': password,
    });
    final token = (data['token'] ?? data['access_token'])?.toString();
    if (token == null || token.isEmpty) {
      throw const ApiException('Сервер не вернул токен авторизации');
    }
    return LoginResult(
      token: token,
      user: StaffUser.fromJson(Map<String, dynamic>.from(data['user'] as Map? ?? {})),
    );
  }

  Future<SupportMe> me() async {
    final data = await _api.get('/support/me');
    return SupportMe.fromJson(data);
  }

  Future<void> logout() async {
    await _api.post('/auth/logout');
  }

  Future<void> registerPushToken({
    required String token,
    String platform = 'android',
    String? projectId,
  }) async {
    await _api.post('/auth/push-token', data: {
      'token': token,
      'platform': platform,
      if (projectId != null && projectId.isNotEmpty) 'project': projectId,
    });
  }

  Future<void> deletePushToken(String token) async {
    await _api.delete('/auth/push-token', data: {'token': token});
  }

  /// Updates the staff member's own display name / avatar. Both are shown to
  /// users in the support chat.
  Future<void> updateProfile({String? name, String? avatar}) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (avatar != null) payload['avatar'] = avatar;
    await _api.patch('/profiles/me', data: payload);
  }

  /// Uploads an image through the existing validated upload endpoint and
  /// returns the served URL.
  Future<String> uploadImage(String filePath) async {
    final data = await _api.upload('/upload', filePath: filePath);
    final url = data['url']?.toString() ?? '';
    if (url.isEmpty) throw const ApiException('Сервер не вернул URL файла');
    return url;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
