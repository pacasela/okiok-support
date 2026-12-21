import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../realtime/ws_providers.dart';
import 'push_service.dart';

final pushServiceProvider = Provider<PushService>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final service = PushService(
    registerToken: (token, projectId) => authRepository.registerPushToken(
      token: token,
      projectId: projectId,
    ),
    deleteToken: authRepository.deletePushToken,
    onMessage: () => ref.read(realtimeTickProvider.notifier).bump(),
  );
  ref.onDispose(service.dispose);
  return service;
});
