import 'package:flutter_test/flutter_test.dart';
import 'package:okiok_support/features/tickets/data/ticket_models.dart';

void main() {
  final row = <String, dynamic>{
    'id': '3f2a9c1b-1111-2222-3333-444455556666',
    'subject': 'Не проходит платёж',
    'ticket_status': 'open',
    'display_status': 'new',
    'status_label': 'Новое',
    'ticket_priority': 'high',
    'priority_label': 'Высокий',
    'ticket_number': 'OK-3F2A9C1B',
    'ticket_category': 'payments',
    'user_name': 'Иван Петров',
    'user_email': 'ivan@example.com',
    'user_phone': '+7 900 000-00-00',
    'user_blocked': false,
    'user_balance': '1500.50',
    'assigned_operator_id': 'op-1',
    'operator_name': 'Анна',
    'created_at': '2026-01-01T10:00:00Z',
    'last_message_body': 'Здравствуйте, не проходит оплата',
    'last_message_at': '2026-01-01T10:01:00Z',
    'last_message_sender_type': 'user',
    'last_message_internal': false,
    'unread_count': 2,
    'pending_admin_requests': 1,
  };

  test('Ticket parses a flat API row', () {
    final ticket = Ticket.fromJson(row);
    expect(ticket.id, row['id']);
    expect(ticket.number, 'OK-3F2A9C1B');
    expect(ticket.subject, 'Не проходит платёж');
    expect(ticket.user.name, 'Иван Петров');
    expect(ticket.user.email, 'ivan@example.com');
    expect(ticket.user.balance, 1500.5);
    expect(ticket.operatorName, 'Анна');
    expect(ticket.unreadCount, 2);
    expect(ticket.pendingAdminRequests, 1);
    expect(ticket.lastMessage?.body, contains('оплата'));
    expect(ticket.isActive, isTrue);
    expect(ticket.priority, 'high');
  });

  test('Ticket tolerates missing optional fields', () {
    final ticket = Ticket.fromJson({'id': 'x'});
    expect(ticket.id, 'x');
    expect(ticket.subject, isNotEmpty);
    expect(ticket.unreadCount, 0);
    expect(ticket.lastMessage, isNull);
  });

  test('TicketFilters equality drives provider reuse', () {
    const a = TicketFilters(status: 'active', priority: 'high');
    const b = TicketFilters(status: 'active', priority: 'high');
    const c = TicketFilters(status: 'closed', priority: 'high');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
  });

  test('TicketFilters builds the query map', () {
    const filters = TicketFilters(status: 'new', query: 'OK-3F2A', overdue: true);
    final query = filters.toQuery(page: 2, limit: 10);
    expect(query['status'], 'new');
    expect(query['q'], 'OK-3F2A');
    expect(query['overdue'], '1');
    expect(query['page'], 2);
    expect(query['limit'], 10);
  });

  test('DashboardBundle parses counters', () {
    final bundle = DashboardBundle.fromJson({
      'stats': {'new_count': 3, 'mine': 2, 'overdue': 1, 'avg_first_response_min': 15},
      'recent_tickets': [row],
    });
    expect(bundle.stats.newCount, 3);
    expect(bundle.stats.mine, 2);
    expect(bundle.stats.overdue, 1);
    expect(bundle.stats.avgFirstResponseMin, 15);
    expect(bundle.recentTickets, hasLength(1));
  });
}
