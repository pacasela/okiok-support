import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import 'listing_models.dart';
import 'listings_repository.dart';

final listingsRepositoryProvider = Provider<ListingsRepository>(
  (ref) => ListingsRepository(ref.watch(apiClientProvider)),
);

final listingDetailProvider = FutureProvider.family<ListingDetail, String>(
  (ref, id) => ref.watch(listingsRepositoryProvider).detail(id),
);
