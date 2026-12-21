import '../../../core/api/api_client.dart';
import 'moderation_models.dart';

class ModerationRepository {
  ModerationRepository(this._api);

  final ApiClient _api;

  Future<List<Complaint>> complaints({String status = 'open'}) async {
    final data = await _api.get('/operator/complaints', query: {'status': status});
    final list = data['complaints'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => Complaint.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> resolveComplaint(
    String id, {
    required String action,
    String comment = '',
  }) =>
      _api.post(
        '/operator/complaints/$id/resolve',
        data: {'action': action, 'moderator_comment': comment},
      );

  Future<List<ReviewComplaint>> reviewComplaints({String status = ''}) async {
    final data = await _api.get(
      '/operator/review-complaints',
      query: {'status': status},
    );
    final list = data['complaints'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => ReviewComplaint.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<void> resolveReviewComplaint(String id, {required String decision}) async {
    await _api.post('/operator/review-complaints/$id/resolve', data: {'decision': decision});
  }
}
