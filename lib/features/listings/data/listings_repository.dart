import '../../../core/api/api_client.dart';
import 'listing_models.dart';

class ListingsRepository {
  ListingsRepository(this._api);

  final ApiClient _api;

  Future<ListingPage> list(ListingFilters filters, {int page = 1, int limit = 30}) async =>
      ListingPage.fromJson(
        await _api.get('/support/listings', query: filters.toQuery(page: page, limit: limit)),
      );

  Future<ListingDetail> detail(String id) async =>
      ListingDetail.fromJson(await _api.get('/support/listings/$id'));

  Future<void> setStatus(String id, {required String status, String reason = ''}) async {
    await _api.post('/support/listings/$id/status', data: {
      'status': status,
      'reason': reason,
    });
  }

  Future<void> update(
    String id, {
    String? title,
    String? description,
    double? price,
  }) async {
    final data = <String, dynamic>{};
    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (price != null) data['price'] = price;
    await _api.patch('/support/listings/$id', data: data);
  }

  Future<void> delete(String id, {required String reason}) async {
    await _api.delete('/support/listings/$id', data: {'reason': reason});
  }
}
