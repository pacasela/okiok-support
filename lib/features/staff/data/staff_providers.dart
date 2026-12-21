import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import 'staff_models.dart';
import 'staff_repository.dart';

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => StaffRepository(ref.watch(apiClientProvider)),
);

final staffListProvider = FutureProvider<List<StaffMember>>(
  (ref) => ref.watch(staffRepositoryProvider).list(),
);

final staffStatsProvider = FutureProvider<List<StaffStatsRow>>(
  (ref) => ref.watch(staffRepositoryProvider).stats(),
);
