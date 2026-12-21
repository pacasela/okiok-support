import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_providers.dart';
import '../realtime/ws_providers.dart';
import '../push/push_providers.dart';
import 'auth_models.dart';
import 'auth_repository.dart';
import 'secure_token_store.dart';

/// Owns the staff session: restores it from secure storage on start,
/// signs in/out and reacts to a 401 from any API call.
class AuthController extends AsyncNotifier<SupportMe?> {
  @override
  Future<SupportMe?> build() async {
    final api = ref.read(apiClientProvider);
    api.onUnauthorized = _handleUnauthorized;

    final store = ref.read(tokenStoreProvider);
    final holder = ref.read(authTokenHolderProvider);
    final token = await store.read();
    if (token == null || token.isEmpty) return null;

    holder.token = token;
    try {
      return await ref.read(authRepositoryProvider).me();
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.isForbidden) {
        holder.token = null;
        await store.clear();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  void _handleUnauthorized() {
    if (!ref.mounted) return;
    ref.read(authTokenHolderProvider).token = null;
    ref.read(tokenStoreProvider).clear();
    try {
      ref.read(wsClientProvider).disconnect();
    } catch (_) {
      // Realtime may not be initialised.
    }
    state = const AsyncData(null);
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final holder = ref.read(authTokenHolderProvider);
      final result = await repo.login(email: email, password: password);
      holder.token = result.token;
      try {
        final me = await repo.me();
        await ref.read(tokenStoreProvider).write(result.token);
        // A previous sign-out may have closed the socket; reconnect for the
        // new session.
        try {
          ref.read(wsClientProvider).connect();
        } catch (_) {
          // Realtime is optional; REST keeps working.
        }
        try {
          ref.read(pushServiceProvider).setAuthed(true);
        } catch (_) {
          // Push is optional too.
        }
        return me;
      } on ApiException catch (e) {
        holder.token = null;
        if (e.isForbidden || e.isUnauthorized) {
          throw const ApiException(
            'Доступ разрешён только сотрудникам поддержки OkiOk',
            statusCode: 403,
          );
        }
        rethrow;
      } catch (_) {
        holder.token = null;
        rethrow;
      }
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(authRepositoryProvider).me());
  }

  Future<void> signOut() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Session may already be revoked; local cleanup still applies.
    }
    try {
      await ref.read(pushServiceProvider).setAuthed(false);
    } catch (_) {
      // Push may not be initialised.
    }
    ref.read(authTokenHolderProvider).token = null;
    await ref.read(tokenStoreProvider).clear();
    try {
      await ref.read(wsClientProvider).disconnect();
    } catch (_) {
      // Realtime may not have been initialised.
    }
    if (ref.mounted) state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, SupportMe?>(AuthController.new);

/// Convenience: current staff permissions checker.
final permissionCheckerProvider = Provider<bool Function(String)>((ref) {
  final me = ref.watch(authControllerProvider).value;
  return (permission) => me?.can(permission) ?? false;
});
