import '../../../core/utils/json.dart';

class TicketUser {
  const TicketUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatar,
    required this.isBlocked,
    required this.balance,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final bool isBlocked;
  final double? balance;

  factory TicketUser.fromJson(Map<String, dynamic> json) => TicketUser(
        id: asStringOr(json['id']),
        name: asStringOr(json['name']),
        email: asStringOr(json['email']),
        phone: asString(json['phone']),
        avatar: asString(json['avatar']),
        isBlocked: asBool(json['is_blocked']),
        balance: asDouble(json['balance']),
      );
}

class TicketLastMessage {
  const TicketLastMessage({
    required this.body,
    required this.createdAt,
    required this.senderType,
    required this.isInternal,
  });

  final String body;
  final DateTime? createdAt;
  final String senderType;
  final bool isInternal;

  factory TicketLastMessage.fromJson(Map<String, dynamic> json) => TicketLastMessage(
        body: asStringOr(json['body']),
        createdAt: asDate(json['created_at']),
        senderType: asStringOr(json['sender_type'], 'user'),
        isInternal: asBool(json['is_internal']),
      );
}

/// Support ticket backed by a `conversations` row with `is_support = true`.
class Ticket {
  const Ticket({
    required this.id,
    required this.number,
    required this.subject,
    required this.status,
    required this.displayStatus,
    required this.statusLabel,
    required this.priority,
    required this.priorityLabel,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    required this.dueAt,
    required this.isOverdue,
    required this.assignedOperatorId,
    required this.operatorName,
    required this.user,
    required this.unreadCount,
    required this.pendingAdminRequests,
    required this.messagesCount,
    required this.lastMessage,
    required this.listingId,
    required this.firstResponseAt,
    required this.resolvedAt,
    required this.closedAt,
    required this.reopenedCount,
  });

  final String id;
  final String number;
  final String subject;
  final String status;
  final String displayStatus;
  final String statusLabel;
  final String priority;
  final String priorityLabel;
  final String category;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? dueAt;
  final bool isOverdue;
  final String? assignedOperatorId;
  final String? operatorName;
  final TicketUser user;
  final int unreadCount;
  final int pendingAdminRequests;
  final int messagesCount;
  final TicketLastMessage? lastMessage;
  final String? listingId;
  final DateTime? firstResponseAt;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final int reopenedCount;

  bool get isActive => !['resolved', 'closed'].contains(status);
  bool get isAssigned => assignedOperatorId != null;

  factory Ticket.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] is Map ? asMap(json['user']) : json;
    final operatorJson = asMap(json['operator']);
    final lastJson = json['last_message'] is Map ? asMap(json['last_message']) : null;
    return Ticket(
      id: asStringOr(json['id']),
      number: asStringOr(json['ticket_number']),
      subject: asStringOr(json['subject'], 'Обращение поддержки'),
      status: asStringOr(json['ticket_status'], 'open'),
      displayStatus: asStringOr(json['display_status'], asStringOr(json['ticket_status'], 'open')),
      statusLabel: asStringOr(json['status_label'], 'Открыто'),
      priority: asStringOr(json['ticket_priority'], 'normal'),
      priorityLabel: asStringOr(json['priority_label'], 'Обычный'),
      category: asStringOr(json['ticket_category'], 'general'),
      createdAt: asDate(json['created_at']),
      updatedAt: asDate(json['updated_at'] ?? json['last_message_at']),
      dueAt: asDate(json['due_at']),
      isOverdue: asBool(json['is_overdue']),
      assignedOperatorId: asString(json['assigned_operator_id']),
      operatorName: asString(json['operator_name'] ?? operatorJson['name']),
      user: TicketUser(
        id: asStringOr(userJson['id'] ?? json['buyer_id']),
        name: asStringOr(userJson['name'] ?? json['user_name']),
        email: asStringOr(userJson['email'] ?? json['user_email']),
        phone: asString(userJson['phone'] ?? json['user_phone']),
        avatar: asString(userJson['avatar'] ?? json['user_avatar']),
        isBlocked: asBool(userJson['is_blocked'] ?? json['user_blocked']),
        balance: asDouble(userJson['balance'] ?? json['user_balance']),
      ),
      unreadCount: asInt(json['unread_count']),
      pendingAdminRequests: asInt(json['pending_admin_requests']),
      messagesCount: asInt(json['messages_count']),
      lastMessage: lastJson != null
          ? TicketLastMessage.fromJson(lastJson)
          : (json['last_message_body'] != null
              ? TicketLastMessage(
                  body: asStringOr(json['last_message_body']),
                  createdAt: asDate(json['last_message_at']),
                  senderType: asStringOr(json['last_message_sender_type'], 'user'),
                  isInternal: asBool(json['last_message_internal']),
                )
              : null),
      listingId: asString(json['listing_id']),
      firstResponseAt: asDate(json['first_response_at']),
      resolvedAt: asDate(json['resolved_at']),
      closedAt: asDate(json['closed_at']),
      reopenedCount: asInt(json['reopened_count']),
    );
  }
}

/// Immutable ticket list query. Equality drives Riverpod/FutureProvider reuse.
class TicketFilters {
  const TicketFilters({
    this.status = 'active',
    this.priority = 'all',
    this.assigned = 'all',
    this.category = 'all',
    this.query = '',
    this.overdue = false,
    this.urgent = false,
    this.sort = 'queue',
  });

  final String status;
  final String priority;
  final String assigned;
  final String category;
  final String query;
  final bool overdue;
  final bool urgent;
  final String sort;

  TicketFilters copyWith({
    String? status,
    String? priority,
    String? assigned,
    String? category,
    String? query,
    bool? overdue,
    bool? urgent,
    String? sort,
  }) =>
      TicketFilters(
        status: status ?? this.status,
        priority: priority ?? this.priority,
        assigned: assigned ?? this.assigned,
        category: category ?? this.category,
        query: query ?? this.query,
        overdue: overdue ?? this.overdue,
        urgent: urgent ?? this.urgent,
        sort: sort ?? this.sort,
      );

  Map<String, dynamic> toQuery({int page = 1, int limit = 30}) => {
        'status': status,
        'priority': priority,
        'assigned': assigned,
        'category': category,
        'q': query,
        'overdue': overdue ? '1' : null,
        'urgent': urgent ? '1' : null,
        'sort': sort,
        'page': page,
        'limit': limit,
      };

  @override
  bool operator ==(Object other) =>
      other is TicketFilters &&
      other.status == status &&
      other.priority == priority &&
      other.assigned == assigned &&
      other.category == category &&
      other.query == query &&
      other.overdue == overdue &&
      other.urgent == urgent &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(status, priority, assigned, category, query, overdue, urgent, sort);
}

class TicketPage {
  const TicketPage({required this.items, required this.total, required this.page});

  final List<Ticket> items;
  final int total;
  final int page;

  factory TicketPage.fromJson(Map<String, dynamic> json) => TicketPage(
        items: asMapList(json['tickets']).map(Ticket.fromJson).toList(growable: false),
        total: asInt(json['total']),
        page: asInt(json['page'], 1),
      );
}

class AdminRequestBrief {
  const AdminRequestBrief({
    required this.id,
    required this.actionType,
    required this.status,
    required this.amount,
    required this.reason,
    required this.createdAt,
    required this.reviewedAt,
    required this.executedAt,
    required this.requesterName,
    required this.reviewerName,
  });

  final String id;
  final String actionType;
  final String status;
  final double? amount;
  final String reason;
  final DateTime? createdAt;
  final DateTime? reviewedAt;
  final DateTime? executedAt;
  final String? requesterName;
  final String? reviewerName;

  factory AdminRequestBrief.fromJson(Map<String, dynamic> json) => AdminRequestBrief(
        id: asStringOr(json['id']),
        actionType: asStringOr(json['action_type']),
        status: asStringOr(json['status']),
        amount: asDouble(json['amount']),
        reason: asStringOr(json['reason']),
        createdAt: asDate(json['created_at']),
        reviewedAt: asDate(json['reviewed_at']),
        executedAt: asDate(json['executed_at']),
        requesterName: asString(json['requester_name']),
        reviewerName: asString(json['reviewer_name']),
      );
}

class TicketHistoryEntry {
  const TicketHistoryEntry({
    required this.id,
    required this.action,
    required this.details,
    required this.createdAt,
    required this.actorName,
    required this.actorRole,
  });

  final String id;
  final String action;
  final Map<String, dynamic> details;
  final DateTime? createdAt;
  final String? actorName;
  final String? actorRole;

  factory TicketHistoryEntry.fromJson(Map<String, dynamic> json) => TicketHistoryEntry(
        id: asStringOr(json['id']),
        action: asStringOr(json['action']),
        details: asMap(json['details']),
        createdAt: asDate(json['created_at']),
        actorName: asString(json['actor_name']),
        actorRole: asString(json['actor_role']),
      );
}

class ListingBrief {
  const ListingBrief({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    required this.currency,
    required this.status,
    required this.images,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String slug;
  final double? price;
  final String currency;
  final String status;
  final List<String> images;
  final DateTime? createdAt;

  factory ListingBrief.fromJson(Map<String, dynamic> json) => ListingBrief(
        id: asStringOr(json['id']),
        title: asStringOr(json['title']),
        slug: asStringOr(json['slug']),
        price: asDouble(json['price']),
        currency: asStringOr(json['currency'], 'RUB'),
        status: asStringOr(json['status']),
        images: (json['images'] is List)
            ? (json['images'] as List).map((e) => e.toString()).toList()
            : const [],
        createdAt: asDate(json['created_at']),
      );
}

class TicketUserStats {
  const TicketUserStats({
    required this.listings,
    required this.tickets,
    required this.purchases,
    required this.sales,
    required this.reviews,
    required this.complaints,
    required this.balance,
    required this.heldAmount,
    required this.bonusBalance,
    required this.isBlocked,
    required this.createdAt,
  });

  final int listings;
  final int tickets;
  final int purchases;
  final int sales;
  final int reviews;
  final int complaints;
  final double? balance;
  final double? heldAmount;
  final double? bonusBalance;
  final bool isBlocked;
  final DateTime? createdAt;

  factory TicketUserStats.fromJson(Map<String, dynamic> json) => TicketUserStats(
        listings: asInt(json['listings']),
        tickets: asInt(json['tickets']),
        purchases: asInt(json['purchases']),
        sales: asInt(json['sales']),
        reviews: asInt(json['reviews']),
        complaints: asInt(json['complaints']),
        balance: asDouble(json['balance']),
        heldAmount: asDouble(json['held_amount']),
        bonusBalance: asDouble(json['bonus_balance']),
        isBlocked: asBool(json['is_blocked']),
        createdAt: asDate(json['created_at']),
      );
}

class TicketDetailBundle {
  const TicketDetailBundle({
    required this.ticket,
    required this.adminRequests,
    required this.history,
    required this.listing,
    required this.userStats,
    required this.totalMessages,
    required this.internalNotes,
  });

  final Ticket ticket;
  final List<AdminRequestBrief> adminRequests;
  final List<TicketHistoryEntry> history;
  final ListingBrief? listing;
  final TicketUserStats? userStats;
  final int totalMessages;
  final int internalNotes;

  factory TicketDetailBundle.fromJson(Map<String, dynamic> json) {
    final messageStats = asMap(json['message_stats']);
    return TicketDetailBundle(
      ticket: Ticket.fromJson(asMap(json['ticket'])),
      adminRequests: asMapList(json['admin_requests']).map(AdminRequestBrief.fromJson).toList(),
      history: asMapList(json['history']).map(TicketHistoryEntry.fromJson).toList(),
      listing: json['listing'] is Map ? ListingBrief.fromJson(asMap(json['listing'])) : null,
      userStats: json['user_stats'] is Map ? TicketUserStats.fromJson(asMap(json['user_stats'])) : null,
      totalMessages: asInt(messageStats['total']),
      internalNotes: asInt(messageStats['internal_notes']),
    );
  }
}

/// Dashboard counters from `GET /api/support/dashboard`.
class DashboardStats {
  const DashboardStats({
    required this.newCount,
    required this.mine,
    required this.inProgress,
    required this.waitingUser,
    required this.waitingAdmin,
    required this.overdue,
    required this.resolvedTotal,
    required this.resolvedToday,
    required this.urgent,
    required this.activeTotal,
    required this.createdToday,
    required this.closedToday,
    required this.avgFirstResponseMin,
    required this.myResolvedToday,
    required this.pendingAdminRequests,
  });

  final int newCount;
  final int mine;
  final int inProgress;
  final int waitingUser;
  final int waitingAdmin;
  final int overdue;
  final int resolvedTotal;
  final int resolvedToday;
  final int urgent;
  final int activeTotal;
  final int createdToday;
  final int closedToday;
  final int avgFirstResponseMin;
  final int myResolvedToday;
  final int pendingAdminRequests;

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        newCount: asInt(json['new_count']),
        mine: asInt(json['mine']),
        inProgress: asInt(json['in_progress']),
        waitingUser: asInt(json['waiting_user']),
        waitingAdmin: asInt(json['waiting_admin']),
        overdue: asInt(json['overdue']),
        resolvedTotal: asInt(json['resolved_total']),
        resolvedToday: asInt(json['resolved_today']),
        urgent: asInt(json['urgent']),
        activeTotal: asInt(json['active_total']),
        createdToday: asInt(json['created_today']),
        closedToday: asInt(json['closed_today']),
        avgFirstResponseMin: asInt(json['avg_first_response_min']),
        myResolvedToday: asInt(json['my_resolved_today']),
        pendingAdminRequests: asInt(json['pending_admin_requests']),
      );
}

class DashboardBundle {
  const DashboardBundle({required this.stats, required this.recentTickets});

  final DashboardStats stats;
  final List<Ticket> recentTickets;

  factory DashboardBundle.fromJson(Map<String, dynamic> json) => DashboardBundle(
        stats: DashboardStats.fromJson(asMap(json['stats'])),
        recentTickets:
            asMapList(json['recent_tickets']).map(Ticket.fromJson).toList(growable: false),
      );
}

class SupportMeta {
  const SupportMeta({
    required this.statuses,
    required this.priorities,
    required this.categories,
    required this.slaHours,
  });

  final List<LabeledOption> statuses;
  final List<LabeledOption> priorities;
  final List<LabeledOption> categories;
  final Map<String, int> slaHours;

  factory SupportMeta.fromJson(Map<String, dynamic> json) => SupportMeta(
        statuses: _options(json['statuses']),
        priorities: _options(json['priorities']),
        categories: _options(json['categories']),
        slaHours: asMap(json['sla_hours']).map((k, v) => MapEntry(k, asInt(v))),
      );

  static List<LabeledOption> _options(Object? value) => asMapList(value)
      .map((e) => LabeledOption(id: asStringOr(e['id']), label: asStringOr(e['label'])))
      .toList(growable: false);
}

class LabeledOption {
  const LabeledOption({required this.id, required this.label});

  final String id;
  final String label;
}
