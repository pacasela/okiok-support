import '../../../core/api/api_client.dart';
import '../../chat/data/chat_models.dart';
import 'ticket_models.dart';

class TicketsRepository {
  TicketsRepository(this._api);

  final ApiClient _api;

  Future<DashboardBundle> dashboard() async =>
      DashboardBundle.fromJson(await _api.get('/support/dashboard'));

  Future<SupportMeta> meta() async => SupportMeta.fromJson(await _api.get('/support/meta'));

  Future<TicketPage> list(TicketFilters filters, {int page = 1, int limit = 30}) async =>
      TicketPage.fromJson(
        await _api.get('/support/tickets', query: filters.toQuery(page: page, limit: limit)),
      );

  Future<TicketDetailBundle> detail(String id) async =>
      TicketDetailBundle.fromJson(await _api.get('/support/tickets/$id'));

  Future<Ticket> create({
    required String userId,
    required String subject,
    required String category,
    required String priority,
    String message = '',
    bool sendToUser = false,
  }) async {
    final data = await _api.post('/support/tickets', data: {
      'user_id': userId,
      'subject': subject,
      'category': category,
      'priority': priority,
      'message': message,
      'send_to_user': sendToUser,
    });
    return Ticket.fromJson(Map<String, dynamic>.from(data['ticket'] as Map));
  }

  Future<Ticket> update(
    String id, {
    String? status,
    String? priority,
    String? category,
    String? assignedOperatorId,
    bool clearAssignee = false,
  }) async {
    final payload = <String, dynamic>{};
    if (status != null) payload['status'] = status;
    if (priority != null) payload['priority'] = priority;
    if (category != null) payload['category'] = category;
    if (clearAssignee) {
      payload['assigned_operator_id'] = null;
    } else if (assignedOperatorId != null) {
      payload['assigned_operator_id'] = assignedOperatorId;
    }
    final data = await _api.patch('/support/tickets/$id', data: payload);
    return Ticket.fromJson(Map<String, dynamic>.from(data['ticket'] as Map));
  }

  Future<ChatMessage> addInternalNote(
    String ticketId, {
    required String body,
    String? filePath,
    String? fileName,
  }) async {
    final data = await _api.upload(
      '/support/tickets/$ticketId/notes',
      fields: {'body': body},
      filePath: filePath,
      fileName: fileName,
    );
    return ChatMessage.fromJson(Map<String, dynamic>.from(data['note'] as Map));
  }

  Future<List<ChatMessage>> messages(String conversationId, {int limit = 300}) async {
    final data = await _api.get(
      '/conversations/$conversationId/messages',
      query: {'limit': limit},
    );
    final list = data['messages'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<ChatMessage> sendMessage(
    String conversationId, {
    required String body,
    String? filePath,
    String? fileName,
  }) async {
    final data = await _api.upload(
      '/conversations/$conversationId/messages',
      fields: {'body': body},
      filePath: filePath,
      fileName: fileName,
    );
    return ChatMessage.fromJson(Map<String, dynamic>.from(data['message'] as Map));
  }

  Future<void> markRead(String conversationId) async {
    await _api.patch('/conversations/$conversationId/read');
  }

  Future<List<QuickMessage>> quickMessages() async {
    final data = await _api.get('/quick-messages');
    final list = data['quickMessages'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => QuickMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }
}
