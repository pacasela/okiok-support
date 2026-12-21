import 'package:flutter_test/flutter_test.dart';
import 'package:okiok_support/features/admin_requests/data/admin_request_models.dart';
import 'package:okiok_support/features/moderation/data/moderation_models.dart';
import 'package:okiok_support/features/payments/data/payment_models.dart';
import 'package:okiok_support/features/staff/data/staff_models.dart';
import 'package:okiok_support/features/users/data/user_models.dart';

void main() {
  test('AdminRequest parses the joined API row', () {
    final request = AdminRequest.fromJson({
      'id': 'req-1',
      'ticket_id': 't-1',
      'ticket_number': 'OK-1234ABCD',
      'ticket_subject': 'Возврат',
      'action_type': 'refund_payment',
      'action_label': 'Возврат платежа',
      'status': 'pending',
      'status_label': 'Ожидает решения',
      'amount': '1500.00',
      'reason': 'Двойное списание',
      'requested_by': 'op-1',
      'requester_name': 'Анна',
      'params': {'payment_id': 'p-1'},
      'created_at': '2026-01-01T10:00:00Z',
    });
    expect(request.id, 'req-1');
    expect(request.ticketNumber, 'OK-1234ABCD');
    expect(request.actionLabel, 'Возврат платежа');
    expect(request.statusLabel, 'Ожидает решения');
    expect(request.amount, 1500);
    expect(request.canReview, isTrue);
    expect(request.params['payment_id'], 'p-1');
  });

  test('AdminRequest is not reviewable once processed', () {
    final request = AdminRequest.fromJson({'id': 'r', 'status': 'executed'});
    expect(request.canReview, isFalse);
  });

  test('Payment parses amounts and nullable fields', () {
    final payment = Payment.fromJson({
      'id': 'p-1',
      'user_id': 'u-1',
      'amount': '250.50',
      'status': 'paid',
      'created_at': '2026-01-01T10:00:00Z',
      'user_name': 'Иван',
    });
    expect(payment.amount, 250.5);
    expect(payment.status, 'paid');
    expect(payment.userName, 'Иван');
    expect(payment.currency, 'RUB');
    expect(payment.description, isNull);
  });

  test('StaffMember parses grants and revokes', () {
    final member = StaffMember.fromJson({
      'id': 's-1',
      'name': 'Пётр',
      'email': 'petr@example.com',
      'role': 'operator',
      'grants': ['payments.manual'],
      'revokes': ['users.ban'],
      'open_tickets': 4,
    });
    expect(member.role, 'operator');
    expect(member.grants, contains('payments.manual'));
    expect(member.revokes, contains('users.ban'));
    expect(member.openTickets, 4);
  });

  test('Complaint parses target information', () {
    final complaint = Complaint.fromJson({
      'id': 'c-1',
      'target_type': 'listing',
      'reason': 'Спам',
      'status': 'open',
      'target_name': 'Объявление',
      'created_at': '2026-01-01T10:00:00Z',
    });
    expect(complaint.targetType, 'listing');
    expect(complaint.reason, 'Спам');
    expect(complaint.status, 'open');
    expect(complaint.targetName, 'Объявление');
  });

  test('AuditEntry parses bigint ids as strings', () {    final entry = AuditEntry.fromJson({
      'id': 42,
      'action': 'ticket.assign',
      'actor_name': 'Анна',
      'details': {'from': null, 'to': 'op-1'},
    });
    expect(entry.id, '42');
    expect(entry.action, 'ticket.assign');
    expect(entry.actorName, 'Анна');
    expect(entry.details['to'], 'op-1');
  });

  test('UserSearchPage parses the paginated users response', () {
    final page = UserSearchPage.fromJson({
      'users': [
        {'id': 'u1', 'name': 'Анна', 'email': 'anna@example.com', 'role': 'operator'},
        {'id': 'u2', 'name': 'Иван', 'email': 'ivan@example.com'},
      ],
      'total': 42,
      'page': 2,
      'limit': 30,
    });
    expect(page.items, hasLength(2));
    expect(page.items.first.name, 'Анна');
    expect(page.items.first.role, 'operator');
    expect(page.items.last.role, 'user');
    expect(page.total, 42);
    expect(page.page, 2);
  });
}
