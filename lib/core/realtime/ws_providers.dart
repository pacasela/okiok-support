import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';
import 'ws_client.dart';

/// `https://your-cms.example/api` → `wss://your-cms.example/ws`
final wsUrlProvider = Provider<String>((ref) {
  final base = Uri.parse(ref.watch(apiBaseUrlProvider));
  return base
      .replace(
        scheme: base.scheme == 'https' ? 'wss' : 'ws',
        path: '/ws',
        query: '',
        fragment: '',
      )
      .toString();
});

final wsClientProvider = Provider<WsClient>((ref) {
  final holder = ref.watch(authTokenHolderProvider);
  final client = WsClient(
    url: ref.watch(wsUrlProvider),
    token: () => holder.token,
  );
  ref.onDispose(client.dispose);
  client.connect();
  return client;
});

final wsEventsProvider = StreamProvider<Map<String, dynamic>>(
  (ref) => ref.watch(wsClientProvider).events,
);

/// Increments on every realtime event; screens listen to reload their data.
class RealtimeTick extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final realtimeTickProvider = NotifierProvider<RealtimeTick, int>(RealtimeTick.new);
