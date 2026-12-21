import '../../../core/api/api_client.dart';
import 'staff_models.dart';

class StaffRepository {
  StaffRepository(this._api);

  final ApiClient _api;

  Future<List<StaffMember>> list() async {
    final data = await _api.get('/support/staff');
    final list = data['staff'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => StaffMember.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<StaffMember> update(
    String id, {
    String? role,
    List<String>? grants,
    List<String>? revokes,
  }) async {
    final payload = <String, dynamic>{};
    if (role != null) payload['role'] = role;
    if (grants != null) payload['grants'] = grants;
    if (revokes != null) payload['revokes'] = revokes;
    final data = await _api.patch('/support/staff/$id', data: payload);
    return StaffMember.fromJson(Map<String, dynamic>.from(data['staff'] as Map));
  }

  Future<List<StaffStatsRow>> stats({String? from, String? to}) async {
    final data = await _api.get('/support/staff/stats', query: {'from': from, 'to': to});
    final list = data['stats'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => StaffStatsRow.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<AuditPage> audit({
    String actorId = '',
    String action = '',
    String entityType = '',
    String entityId = '',
    String from = '',
    String to = '',
    int page = 1,
    int limit = 50,
  }) async =>
      AuditPage.fromJson(
        await _api.get('/support/audit', query: {
          'actor_id': actorId,
          'action': action,
          'entity_type': entityType,
          'entity_id': entityId,
          'from': from,
          'to': to,
          'page': page,
          'limit': limit,
        }),
      );
}
