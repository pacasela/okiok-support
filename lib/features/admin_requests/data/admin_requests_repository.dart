import '../../../core/api/api_client.dart';
import 'admin_request_models.dart';

class AdminRequestsRepository {
  AdminRequestsRepository(this._api);

  final ApiClient _api;

  Future<AdminRequestPage> list(
    AdminRequestFilters filters, {
    int page = 1,
    int limit = 30,
  }) async =>
      AdminRequestPage.fromJson(
        await _api.get('/admin-requests', query: filters.toQuery(page: page, limit: limit)),
      );

  Future<AdminRequest> detail(String id) async {
    final data = await _api.get('/admin-requests/$id');
    return AdminRequest.fromJson(Map<String, dynamic>.from(data['request'] as Map));
  }

  Future<AdminRequest> create({
    required String ticketId,
    required String actionType,
    required String reason,
    String? targetUserId,
    String? paymentId,
    double? amount,
    String? direction,
    Map<String, dynamic> params = const {},
    String? idempotencyKey,
  }) async {
    final data = await _api.post(
      '/admin-requests',
      data: {
        'ticket_id': ticketId,
        'action_type': actionType,
        'reason': reason,
        'target_user_id': targetUserId,
        'payment_id': paymentId,
        'amount': amount,
        'direction': direction,
        'params': params,
        'idempotency_key': idempotencyKey,
      },
    );
    return AdminRequest.fromJson(Map<String, dynamic>.from(data['request'] as Map));
  }

  Future<AdminRequest> approve(String id, {String comment = ''}) async {
    final data = await _api.post('/admin-requests/$id/approve', data: {'comment': comment});
    return AdminRequest.fromJson(Map<String, dynamic>.from(data['request'] as Map));
  }

  Future<AdminRequest> reject(String id, {required String comment}) async {
    final data = await _api.post('/admin-requests/$id/reject', data: {'comment': comment});
    return AdminRequest.fromJson(Map<String, dynamic>.from(data['request'] as Map));
  }
}
