import '../../../core/api/api_client.dart';
import '../../tickets/data/ticket_models.dart';
import 'user_models.dart';

class UsersRepository {
  UsersRepository(this._api);

  final ApiClient _api;

  Future<UserSearchPage> list({String query = '', int page = 1, int limit = 30}) async =>
      UserSearchPage.fromJson(
        await _api.get(
          '/support/users/search',
          query: {'q': query, 'page': page, 'limit': limit},
        ),
      );

  Future<List<UserSearchResult>> search(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) return const [];
    return (await list(query: query.trim(), limit: limit)).items;
  }

  Future<UserOverview> overview(String id) async =>
      UserOverview.fromJson(await _api.get('/support/users/$id/overview'));

  Future<UserFinance> finance(String id, {int page = 1, int limit = 30}) async =>
      UserFinance.fromJson(
        await _api.get('/support/users/$id/finance', query: {'page': page, 'limit': limit}),
      );

  Future<List<Ticket>> tickets(String id) async {
    final data = await _api.get('/support/users/$id/tickets');
    final list = data['tickets'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => Ticket.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<List<ListingSummary>> listings(String id) async {
    final data = await _api.get('/support/users/$id/listings');
    final list = data['listings'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => ListingSummary.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<void> setBlocked(String id, {required bool blocked, String reason = ''}) async {
    await _api.post(
      '/operator/users/$id/ban',
      data: {'blocked': blocked, 'reason': reason},
    );
  }

  /// Administrator balance correction through the existing audited mechanism
  /// (`POST /admin/payments/manual` → adjustBalance).
  Future<void> adjustBalance(
    String id, {
    required double amount,
    required String direction,
    String comment = '',
  }) async {
    await _api.post('/admin/payments/manual', data: {
      'user_id': id,
      'amount': amount,
      'direction': direction,
      'comment': comment,
    });
  }

  /// Administrator edit of another user's profile fields.
  Future<void> updateUser(
    String id, {
    String? name,
    String? email,
    String? phone,
    String? businessName,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (email != null) payload['email'] = email;
    if (phone != null) payload['phone'] = phone;
    if (businessName != null) payload['business_name'] = businessName;
    await _api.patch('/support/users/$id', data: payload);
  }
}
