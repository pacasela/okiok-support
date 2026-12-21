import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/realtime/ws_providers.dart';
import 'ticket_models.dart';
import 'tickets_repository.dart';

final ticketsRepositoryProvider = Provider<TicketsRepository>(
  (ref) => TicketsRepository(ref.watch(apiClientProvider)),
);

/// Dashboard counters. Refetches on every realtime event (ticket/message).
final dashboardProvider = FutureProvider<DashboardBundle>((ref) {
  ref.watch(realtimeTickProvider);
  return ref.watch(ticketsRepositoryProvider).dashboard();
});

final supportMetaProvider = FutureProvider<SupportMeta>(
  (ref) => ref.watch(ticketsRepositoryProvider).meta(),
);
