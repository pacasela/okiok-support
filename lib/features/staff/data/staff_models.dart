import '../../../core/utils/json.dart';

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatar,
    required this.isBlocked,
    required this.createdAt,
    required this.grants,
    required this.revokes,
    required this.openTickets,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String? avatar;
  final bool isBlocked;
  final DateTime? createdAt;
  final List<String> grants;
  final List<String> revokes;
  final int openTickets;

  factory StaffMember.fromJson(Map<String, dynamic> json) => StaffMember(
        id: asStringOr(json['id']),
        name: asStringOr(json['name']),
        email: asStringOr(json['email']),
        role: asStringOr(json['role']),
        avatar: asString(json['avatar']),
        isBlocked: asBool(json['is_blocked']),
        createdAt: asDate(json['created_at']),
        grants: asStringList(json['grants']),
        revokes: asStringList(json['revokes']),
        openTickets: asInt(json['open_tickets']),
      );
}

class StaffStatsRow {
  const StaffStatsRow({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.assigned,
    required this.resolved,
    required this.openNow,
    required this.avgFirstResponseMin,
    required this.avgResolutionMin,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final int assigned;
  final int resolved;
  final int openNow;
  final int avgFirstResponseMin;
  final int avgResolutionMin;

  factory StaffStatsRow.fromJson(Map<String, dynamic> json) => StaffStatsRow(
        id: asStringOr(json['id']),
        name: asStringOr(json['name']),
        email: asStringOr(json['email']),
        role: asStringOr(json['role']),
        assigned: asInt(json['assigned']),
        resolved: asInt(json['resolved']),
        openNow: asInt(json['open_now']),
        avgFirstResponseMin: asInt(json['avg_first_response_min']),
        avgResolutionMin: asInt(json['avg_resolution_min']),
      );
}

class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.actorId,
    required this.actorRole,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.details,
    required this.ip,
    required this.createdAt,
    required this.actorName,
    required this.actorEmail,
  });

  final String id;
  final String? actorId;
  final String? actorRole;
  final String action;
  final String? entityType;
  final String? entityId;
  final Map<String, dynamic> details;
  final String? ip;
  final DateTime? createdAt;
  final String? actorName;
  final String? actorEmail;

  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
        id: asStringOr(json['id']),
        actorId: asString(json['actor_id']),
        actorRole: asString(json['actor_role']),
        action: asStringOr(json['action']),
        entityType: asString(json['entity_type']),
        entityId: asString(json['entity_id']),
        details: asMap(json['details']),
        ip: asString(json['ip']),
        createdAt: asDate(json['created_at']),
        actorName: asString(json['actor_name']),
        actorEmail: asString(json['actor_email']),
      );
}

class AuditPage {
  const AuditPage({required this.items, required this.total, required this.page});

  final List<AuditEntry> items;
  final int total;
  final int page;

  factory AuditPage.fromJson(Map<String, dynamic> json) => AuditPage(
        items: asMapList(json['entries']).map(AuditEntry.fromJson).toList(growable: false),
        total: asInt(json['total']),
        page: asInt(json['page'], 1),
      );
}
