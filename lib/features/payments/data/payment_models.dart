import '../../../core/utils/json.dart';

class Payment {
  const Payment({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.type,
    required this.description,
    required this.createdAt,
    required this.paidAt,
    required this.refundedAt,
    required this.externalId,
    required this.userName,
    required this.userEmail,
  });

  final String id;
  final String userId;
  final double amount;
  final String currency;
  final String status;
  final String? type;
  final String? description;
  final DateTime? createdAt;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final String? externalId;
  final String? userName;
  final String? userEmail;

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: asStringOr(json['id']),
        userId: asStringOr(json['user_id']),
        amount: asDouble(json['amount']) ?? 0,
        currency: asStringOr(json['currency'], 'RUB'),
        status: asStringOr(json['status'], 'pending'),
        type: asString(json['type']),
        description: asString(json['description']),
        createdAt: asDate(json['created_at']),
        paidAt: asDate(json['paid_at']),
        refundedAt: asDate(json['refunded_at']),
        externalId: asString(json['external_id']),
        userName: asString(json['user_name']),
        userEmail: asString(json['user_email']),
      );
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.status,
    required this.reference,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String type;
  final double amount;
  final String status;
  final String? reference;
  final String? comment;
  final DateTime? createdAt;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
        id: asStringOr(json['id']),
        type: asStringOr(json['type']),
        amount: asDouble(json['amount']) ?? 0,
        status: asStringOr(json['status']),
        reference: asString(json['reference']),
        comment: asString(json['comment']),
        createdAt: asDate(json['created_at']),
      );
}

class PaymentDetail {
  const PaymentDetail({
    required this.payment,
    required this.ledger,
    required this.adminRequests,
  });

  final Payment payment;
  final List<LedgerEntry> ledger;
  final List<Map<String, dynamic>> adminRequests;

  factory PaymentDetail.fromJson(Map<String, dynamic> json) => PaymentDetail(
        payment: Payment.fromJson(asMap(json['payment'])),
        ledger: asMapList(json['ledger']).map(LedgerEntry.fromJson).toList(growable: false),
        adminRequests: asMapList(json['admin_requests']),
      );
}

class PaymentPage {
  const PaymentPage({required this.items, required this.total, required this.page});

  final List<Payment> items;
  final int total;
  final int page;

  factory PaymentPage.fromJson(Map<String, dynamic> json) => PaymentPage(
        items: asMapList(json['payments']).map(Payment.fromJson).toList(growable: false),
        total: asInt(json['total']),
        page: asInt(json['page'], 1),
      );
}

class PaymentFilters {
  const PaymentFilters({
    this.query = '',
    this.status = 'all',
    this.type = '',
    this.userId = '',
    this.from = '',
    this.to = '',
  });

  final String query;
  final String status;
  final String type;
  final String userId;
  final String from;
  final String to;

  PaymentFilters copyWith({
    String? query,
    String? status,
    String? type,
    String? userId,
    String? from,
    String? to,
  }) =>
      PaymentFilters(
        query: query ?? this.query,
        status: status ?? this.status,
        type: type ?? this.type,
        userId: userId ?? this.userId,
        from: from ?? this.from,
        to: to ?? this.to,
      );

  Map<String, dynamic> toQuery({int page = 1, int limit = 30}) => {
        'q': query,
        'status': status,
        'type': type,
        'user_id': userId,
        'from': from,
        'to': to,
        'page': page,
        'limit': limit,
      };

  @override
  bool operator ==(Object other) =>
      other is PaymentFilters &&
      other.query == query &&
      other.status == status &&
      other.type == type &&
      other.userId == userId &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(query, status, type, userId, from, to);
}
