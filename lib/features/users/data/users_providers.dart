import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../tickets/data/ticket_models.dart';
import 'user_models.dart';
import 'users_repository.dart';

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => UsersRepository(ref.watch(apiClientProvider)),
);

/// User search results by exact/partial id, phone, email, name or login.
final userSearchProvider = FutureProvider.family<List<UserSearchResult>, String>(
  (ref, query) => ref.watch(usersRepositoryProvider).search(query),
);

final userOverviewProvider = FutureProvider.family<UserOverview, String>(
  (ref, id) => ref.watch(usersRepositoryProvider).overview(id),
);

final userFinanceProvider = FutureProvider.family<UserFinance, String>(
  (ref, id) => ref.watch(usersRepositoryProvider).finance(id),
);

final userTicketsProvider = FutureProvider.family<List<Ticket>, String>(
  (ref, id) => ref.watch(usersRepositoryProvider).tickets(id),
);

final userListingsProvider = FutureProvider.family<List<ListingSummary>, String>(
  (ref, id) => ref.watch(usersRepositoryProvider).listings(id),
);
