import '../../../core/api/api_client.dart';
import 'payment_models.dart';

class PaymentsRepository {
  PaymentsRepository(this._api);

  final ApiClient _api;

  Future<PaymentPage> list(PaymentFilters filters, {int page = 1, int limit = 30}) async =>
      PaymentPage.fromJson(
        await _api.get('/support/payments', query: filters.toQuery(page: page, limit: limit)),
      );

  Future<PaymentDetail> detail(String id) async =>
      PaymentDetail.fromJson(await _api.get('/support/payments/$id'));

  Future<void> refund(String id) async {
    await _api.post('/support/payments/$id/refund');
  }
}
