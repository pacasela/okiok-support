import '../../../core/utils/json.dart';

class AdminRequest {
  const AdminRequest({
    required this.id,
    required this.ticketId,
    required this.ticketNumber,
    required this.ticketSubject,
    required this.ticketStatus,
    required this.ticketPriority,
    required this.ticketUserId,
    required this.ticketUserName,
    required this.ticketUserEmail,
    required this.actionType,
    required this.actionLabel,
    required this.targetUserId,
    required this.targetUserName,
    required this.targetUserEmail,
    required this.targetUserBlocked,
    required this.paymentId,
    required this.paymentAmount,
    required this.paymentStatus,
    required this.paymentType,
    required this.paymentCreatedAt,
    required this.amount,
    required this.direction,
    required this.params,
    required this.reason,
    required this.status,
    required this.statusLabel,
    required this.requestedBy,
    required this.requesterName,
    required this.requesterEmail,
    required this.requesterRole,
    required this.reviewedBy,
    required this.reviewerName,
    required this.reviewedAt,
    required this.reviewComment,
    required this.executedAt,
    required this.executionResult,
    required this.createdAt,
  });

  final String id;
  final String ticketId;
  final String ticketNumber;
  final String? ticketSubject;
  final String? ticketStatus;
  final String? ticketPriority;
  final String? ticketUserId;
  final String? ticketUserName;
  final String? ticketUserEmail;

  final String actionType;
  final String actionLabel;
  final String? targetUserId;
  final String? targetUserName;
  final String? targetUserEmail;
  final bool targetUserBlocked;

  final String? paymentId;
  final double? paymentAmount;
  final String? paymentStatus;
  final String? paymentType;
  final DateTime? paymentCreatedAt;

  final double? amount;
  final String? direction;
  final Map<String, dynamic> params;
  final String reason;

  final String status;
  final String statusLabel;
  final String requestedBy;
  final String? requesterName;
  final String? requesterEmail;
  final String? requesterRole;
  final String? reviewedBy;
  final String? reviewerName;
  final DateTime? reviewedAt;
  final String? reviewComment;
  final DateTime? executedAt;
  final Map<String, dynamic> executionResult;
  final DateTime? createdAt;

  bool get canReview => status == 'pending';

  factory AdminRequest.fromJson(Map<String, dynamic> json) => AdminRequest(
        id: asStringOr(json['id']),
        ticketId: asStringOr(json['ticket_id']),
        ticketNumber: asStringOr(json['ticket_number']),
        ticketSubject: asString(json['ticket_subject']),
        ticketStatus: asString(json['ticket_status']),
        ticketPriority: asString(json['ticket_priority']),
        ticketUserId: asString(json['ticket_user_id']),
        ticketUserName: asString(json['ticket_user_name']),
        ticketUserEmail: asString(json['ticket_user_email']),
        actionType: asStringOr(json['action_type']),
        actionLabel: asStringOr(json['action_label'], asStringOr(json['action_type'])),
        targetUserId: asString(json['target_user_id']),
        targetUserName: asString(json['target_user_name']),
        targetUserEmail: asString(json['target_user_email']),
        targetUserBlocked: asBool(json['target_user_blocked']),
        paymentId: asString(json['payment_id']),
        paymentAmount: asDouble(json['payment_amount']),
        paymentStatus: asString(json['payment_status']),
        paymentType: asString(json['payment_type']),
        paymentCreatedAt: asDate(json['payment_created_at']),
        amount: asDouble(json['amount']),
        direction: asString(json['direction']),
        params: asMap(json['params']),
        reason: asStringOr(json['reason']),
        status: asStringOr(json['status'], 'pending'),
        statusLabel: asStringOr(json['status_label'], asStringOr(json['status'])),
        requestedBy: asStringOr(json['requested_by']),
        requesterName: asString(json['requester_name']),
        requesterEmail: asString(json['requester_email']),
        requesterRole: asString(json['requester_role']),
        reviewedBy: asString(json['reviewed_by']),
        reviewerName: asString(json['reviewer_name']),
        reviewedAt: asDate(json['reviewed_at']),
        reviewComment: asString(json['review_comment']),
        executedAt: asDate(json['executed_at']),
        executionResult: asMap(json['execution_result']),
        createdAt: asDate(json['created_at']),
      );
}

class AdminRequestPage {
  const AdminRequestPage({required this.items, required this.total, required this.page});

  final List<AdminRequest> items;
  final int total;
  final int page;

  factory AdminRequestPage.fromJson(Map<String, dynamic> json) => AdminRequestPage(
        items: asMapList(json['requests']).map(AdminRequest.fromJson).toList(growable: false),
        total: asInt(json['total']),
        page: asInt(json['page'], 1),
      );
}

class AdminRequestFilters {
  const AdminRequestFilters({
    this.status = 'all',
    this.mine = false,
    this.actionType = '',
    this.ticketId = '',
  });

  final String status;
  final bool mine;
  final String actionType;
  final String ticketId;

  AdminRequestFilters copyWith({
    String? status,
    bool? mine,
    String? actionType,
    String? ticketId,
  }) =>
      AdminRequestFilters(
        status: status ?? this.status,
        mine: mine ?? this.mine,
        actionType: actionType ?? this.actionType,
        ticketId: ticketId ?? this.ticketId,
      );

  Map<String, dynamic> toQuery({int page = 1, int limit = 30}) => {
        'status': status,
        'mine': mine ? '1' : null,
        'action_type': actionType,
        'ticket_id': ticketId,
        'page': page,
        'limit': limit,
      };

  @override
  bool operator ==(Object other) =>
      other is AdminRequestFilters &&
      other.status == status &&
      other.mine == mine &&
      other.actionType == actionType &&
      other.ticketId == ticketId;

  @override
  int get hashCode => Object.hash(status, mine, actionType, ticketId);
}
