import '../../../core/utils/json.dart';
import '../../payments/data/payment_models.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    required this.businessName,
    required this.businessLogo,
    required this.businessDescription,
    required this.isBlocked,
    required this.blockedAt,
    required this.blockedReason,
    required this.createdAt,
    required this.emailVerified,
    required this.phoneVerified,
    required this.balance,
    required this.heldAmount,
    required this.bonusBalance,
    required this.rating,
    required this.verified,
    required this.avatar,
    required this.birthday,
  });

  final String id;
  final String email;
  final String name;
  final String? phone;
  final String role;
  final String? businessName;
  final String? businessLogo;
  final String? businessDescription;
  final bool isBlocked;
  final DateTime? blockedAt;
  final String? blockedReason;
  final DateTime? createdAt;
  final bool emailVerified;
  final bool phoneVerified;
  final double? balance;
  final double? heldAmount;
  final double? bonusBalance;
  final double? rating;
  final bool verified;
  final String? avatar;
  final String? birthday;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: asStringOr(json['id']),
        email: asStringOr(json['email']),
        name: asStringOr(json['name']),
        phone: asString(json['phone']),
        role: asStringOr(json['role'], 'user'),
        businessName: asString(json['business_name']),
        businessLogo: asString(json['business_logo']),
        businessDescription: asString(json['business_description']),
        isBlocked: asBool(json['is_blocked']),
        blockedAt: asDate(json['blocked_at']),
        blockedReason: asString(json['blocked_reason']),
        createdAt: asDate(json['created_at']),
        emailVerified: asBool(json['email_verified']),
        phoneVerified: asBool(json['phone_verified']),
        balance: asDouble(json['balance']),
        heldAmount: asDouble(json['held_amount']),
        bonusBalance: asDouble(json['bonus_balance']),
        rating: asDouble(json['rating']),
        verified: asBool(json['verified']),
        avatar: asString(json['avatar']),
        birthday: asString(json['birthday']),
      );
}

class UserSearchResult {
  const UserSearchResult({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.avatar,
    required this.balance,
    required this.heldAmount,
    required this.isBlocked,
    required this.businessName,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? avatar;
  final double? balance;
  final double? heldAmount;
  final bool isBlocked;
  final String? businessName;
  final DateTime? createdAt;

  factory UserSearchResult.fromJson(Map<String, dynamic> json) => UserSearchResult(
        id: asStringOr(json['id']),
        name: asStringOr(json['name']),
        email: asStringOr(json['email']),
        phone: asString(json['phone']),
        role: asStringOr(json['role'], 'user'),
        avatar: asString(json['avatar']),
        balance: asDouble(json['balance']),
        heldAmount: asDouble(json['held_amount']),
        isBlocked: asBool(json['is_blocked']),
        businessName: asString(json['business_name']),
        createdAt: asDate(json['created_at']),
      );
}

class CompanyBrief {
  const CompanyBrief({
    required this.id,
    required this.name,
    required this.slug,
    required this.logo,
    required this.status,
    required this.isVerified,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String slug;
  final String? logo;
  final String status;
  final bool isVerified;
  final bool isActive;
  final DateTime? createdAt;

  factory CompanyBrief.fromJson(Map<String, dynamic> json) => CompanyBrief(
        id: asStringOr(json['id']),
        name: asStringOr(json['name']),
        slug: asStringOr(json['slug']),
        logo: asString(json['logo']),
        status: asStringOr(json['status']),
        isVerified: asBool(json['is_verified']),
        isActive: asBool(json['is_active']),
        createdAt: asDate(json['created_at']),
      );
}

class UserCounts {
  const UserCounts({
    required this.listingsTotal,
    required this.listingsActive,
    required this.ticketsTotal,
    required this.ticketsOpen,
    required this.purchases,
    required this.sales,
    required this.reviewsReceived,
    required this.complaintsOpen,
    required this.activeSessions,
    required this.paymentsPaid,
    required this.paymentsTotal,
    required this.adminRequests,
  });

  final int listingsTotal;
  final int listingsActive;
  final int ticketsTotal;
  final int ticketsOpen;
  final int purchases;
  final int sales;
  final int reviewsReceived;
  final int complaintsOpen;
  final int activeSessions;
  final int paymentsPaid;
  final double paymentsTotal;
  final int adminRequests;

  factory UserCounts.fromJson(Map<String, dynamic> json) => UserCounts(
        listingsTotal: asInt(json['listings_total']),
        listingsActive: asInt(json['listings_active']),
        ticketsTotal: asInt(json['tickets_total']),
        ticketsOpen: asInt(json['tickets_open']),
        purchases: asInt(json['purchases']),
        sales: asInt(json['sales']),
        reviewsReceived: asInt(json['reviews_received']),
        complaintsOpen: asInt(json['complaints_open']),
        activeSessions: asInt(json['active_sessions']),
        paymentsPaid: asInt(json['payments_paid']),
        paymentsTotal: asDouble(json['payments_total']) ?? 0,
        adminRequests: asInt(json['admin_requests']),
      );
}

class TicketBrief {
  const TicketBrief({
    required this.id,
    required this.number,
    required this.subject,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.operatorName,
  });

  final String id;
  final String number;
  final String subject;
  final String status;
  final String priority;
  final DateTime? createdAt;
  final String? operatorName;

  factory TicketBrief.fromJson(Map<String, dynamic> json) => TicketBrief(
        id: asStringOr(json['id']),
        number: asStringOr(json['ticket_number']),
        subject: asStringOr(json['subject'], 'Обращение'),
        status: asStringOr(json['ticket_status'], 'open'),
        priority: asStringOr(json['ticket_priority'], 'normal'),
        createdAt: asDate(json['created_at']),
        operatorName: asString(json['operator_name']),
      );
}

class ListingSummary {
  const ListingSummary({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    required this.currency,
    required this.status,
    required this.images,
    required this.city,
    required this.viewsCount,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String slug;
  final double? price;
  final String currency;
  final String status;
  final List<String> images;
  final String? city;
  final int viewsCount;
  final DateTime? createdAt;

  String? get cover => images.isEmpty ? null : images.first;

  factory ListingSummary.fromJson(Map<String, dynamic> json) => ListingSummary(
        id: asStringOr(json['id']),
        title: asStringOr(json['title']),
        slug: asStringOr(json['slug']),
        price: asDouble(json['price']),
        currency: asStringOr(json['currency'], 'RUB'),
        status: asStringOr(json['status']),
        images: json['images'] is List
            ? (json['images'] as List).map((e) => e.toString()).toList()
            : const [],
        city: asString(json['city']),
        viewsCount: asInt(json['views_count']),
        createdAt: asDate(json['created_at']),
      );
}

class RequestSummary {
  const RequestSummary({
    required this.id,
    required this.actionType,
    required this.status,
    required this.amount,
    required this.reason,
    required this.createdAt,
    required this.ticketSubject,
  });

  final String id;
  final String actionType;
  final String status;
  final double? amount;
  final String reason;
  final DateTime? createdAt;
  final String? ticketSubject;

  factory RequestSummary.fromJson(Map<String, dynamic> json) => RequestSummary(
        id: asStringOr(json['id']),
        actionType: asStringOr(json['action_type']),
        status: asStringOr(json['status']),
        amount: asDouble(json['amount']),
        reason: asStringOr(json['reason']),
        createdAt: asDate(json['created_at']),
        ticketSubject: asString(json['ticket_subject']),
      );
}

class StaffActionEntry {
  const StaffActionEntry({
    required this.id,
    required this.action,
    required this.details,
    required this.createdAt,
    required this.actorName,
  });

  final String id;
  final String action;
  final Map<String, dynamic> details;
  final DateTime? createdAt;
  final String? actorName;

  factory StaffActionEntry.fromJson(Map<String, dynamic> json) => StaffActionEntry(
        id: asStringOr(json['id']),
        action: asStringOr(json['action']),
        details: asMap(json['details']),
        createdAt: asDate(json['created_at']),
        actorName: asString(json['actor_name']),
      );
}

class UserOverview {
  const UserOverview({
    required this.user,
    required this.companies,
    required this.counts,
    required this.recentPayments,
    required this.recentLedger,
    required this.recentTickets,
    required this.recentListings,
    required this.recentAdminRequests,
    required this.staffActions,
  });

  final UserProfile user;
  final List<CompanyBrief> companies;
  final UserCounts counts;
  final List<Payment> recentPayments;
  final List<LedgerEntry> recentLedger;
  final List<TicketBrief> recentTickets;
  final List<ListingSummary> recentListings;
  final List<RequestSummary> recentAdminRequests;
  final List<StaffActionEntry> staffActions;

  factory UserOverview.fromJson(Map<String, dynamic> json) => UserOverview(
        user: UserProfile.fromJson(asMap(json['user'])),
        companies: asMapList(json['companies']).map(CompanyBrief.fromJson).toList(growable: false),
        counts: UserCounts.fromJson(asMap(json['counts'])),
        recentPayments:
            asMapList(json['recent_payments']).map(Payment.fromJson).toList(growable: false),
        recentLedger:
            asMapList(json['recent_ledger']).map(LedgerEntry.fromJson).toList(growable: false),
        recentTickets:
            asMapList(json['recent_tickets']).map(TicketBrief.fromJson).toList(growable: false),
        recentListings:
            asMapList(json['recent_listings']).map(ListingSummary.fromJson).toList(growable: false),
        recentAdminRequests: asMapList(json['recent_admin_requests'])
            .map(RequestSummary.fromJson)
            .toList(growable: false),
        staffActions:
            asMapList(json['staff_actions']).map(StaffActionEntry.fromJson).toList(growable: false),
      );
}

class ServiceOrderBrief {
  const ServiceOrderBrief({
    required this.id,
    required this.status,
    required this.price,
    required this.startsAt,
    required this.expiresAt,
    required this.serviceName,
    required this.listingTitle,
  });

  final String id;
  final String status;
  final double? price;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final String? serviceName;
  final String? listingTitle;

  factory ServiceOrderBrief.fromJson(Map<String, dynamic> json) => ServiceOrderBrief(
        id: asStringOr(json['id']),
        status: asStringOr(json['status']),
        price: asDouble(json['price']),
        startsAt: asDate(json['starts_at']),
        expiresAt: asDate(json['expires_at']),
        serviceName: asString(json['service_name']),
        listingTitle: asString(json['listing_title']),
      );
}

class PromoRedemption {
  const PromoRedemption({
    required this.amount,
    required this.usedAt,
    required this.campaignName,
    required this.code,
  });

  final double? amount;
  final DateTime? usedAt;
  final String? campaignName;
  final String? code;

  factory PromoRedemption.fromJson(Map<String, dynamic> json) => PromoRedemption(
        amount: asDouble(json['amount']),
        usedAt: asDate(json['used_at']),
        campaignName: asString(json['campaign_name']),
        code: asString(json['code']),
      );
}

class UserFinance {
  const UserFinance({
    required this.user,
    required this.payments,
    required this.paymentsTotal,
    required this.ledger,
    required this.ledgerTotal,
    required this.serviceOrders,
    required this.promoRedemptions,
    required this.page,
    required this.limit,
  });

  final UserProfile user;
  final List<Payment> payments;
  final int paymentsTotal;
  final List<LedgerEntry> ledger;
  final int ledgerTotal;
  final List<ServiceOrderBrief> serviceOrders;
  final List<PromoRedemption> promoRedemptions;
  final int page;
  final int limit;

  factory UserFinance.fromJson(Map<String, dynamic> json) => UserFinance(
        user: UserProfile.fromJson(asMap(json['user'])),
        payments: asMapList(json['payments']).map(Payment.fromJson).toList(growable: false),
        paymentsTotal: asInt(json['payments_total']),
        ledger: asMapList(json['ledger']).map(LedgerEntry.fromJson).toList(growable: false),
        ledgerTotal: asInt(json['ledger_total']),
        serviceOrders: asMapList(json['service_orders'])
            .map(ServiceOrderBrief.fromJson)
            .toList(growable: false),
        promoRedemptions: asMapList(json['promo_redemptions'])
            .map(PromoRedemption.fromJson)
            .toList(growable: false),
        page: asInt(json['page'], 1),
        limit: asInt(json['limit'], 30),
      );
}

class UserSearchPage {
  const UserSearchPage({required this.items, required this.total, required this.page});

  final List<UserSearchResult> items;
  final int total;
  final int page;

  factory UserSearchPage.fromJson(Map<String, dynamic> json) => UserSearchPage(
        items: asMapList(json['users']).map(UserSearchResult.fromJson).toList(growable: false),
        total: asInt(json['total']),
        page: asInt(json['page'], 1),
      );
}
