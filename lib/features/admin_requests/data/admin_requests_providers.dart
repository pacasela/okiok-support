import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/realtime/ws_providers.dart';
import 'admin_request_models.dart';
import 'admin_requests_repository.dart';

final adminRequestsRepositoryProvider = Provider<AdminRequestsRepository>(
  (ref) => AdminRequestsRepository(ref.watch(apiClientProvider)),
);

/// Count of requests waiting for an administrator (dashboard badge).
final pendingAdminRequestsCountProvider = FutureProvider<int>((ref) async {
  ref.watch(realtimeTickProvider);
  final page = await ref.watch(adminRequestsRepositoryProvider).list(
        const AdminRequestFilters(status: 'pending'),
        limit: 1,
      );
  return page.total;
});
