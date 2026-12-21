import 'package:flutter_test/flutter_test.dart';
import 'package:okiok_support/core/security/permissions.dart';

void main() {
  test('admin defaults cover everything', () {
    final defaults = Permission.defaultsForRole('admin');
    expect(defaults, contains('*'));
  });

  test('operator cannot review admin requests or manage staff', () {
    final defaults = Permission.defaultsForRole('operator');
    expect(defaults, contains(Permission.adminRequestsCreate));
    expect(defaults, isNot(contains(Permission.adminRequestsReview)));
    expect(defaults, isNot(contains(Permission.paymentsManual)));
    expect(defaults, isNot(contains(Permission.staffManage)));
    expect(defaults, isNot(contains(Permission.ticketsViewAll)));
  });

  test('senior operator sees all tickets and stats', () {
    final defaults = Permission.defaultsForRole('senior_operator');
    expect(defaults, contains(Permission.ticketsViewAll));
    expect(defaults, contains(Permission.ticketsTransfer));
    expect(defaults, contains(Permission.staffStats));
    expect(defaults, isNot(contains(Permission.adminRequestsReview)));
  });

  test('regular user has no staff permissions', () {
    expect(Permission.defaultsForRole('user'), isEmpty);
  });

  test('every permission has a Russian label', () {
    for (final permission in Permission.all) {
      expect(Permission.labels[permission], isNotNull, reason: permission);
    }
  });
}
