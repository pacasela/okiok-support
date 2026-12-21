import '../../../core/utils/json.dart';

class ListingAdmin {
  const ListingAdmin({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    required this.currency,
    required this.status,
    required this.images,
    required this.city,
    required this.viewsCount,
    required this.isFeatured,
    required this.isUrgent,
    required this.createdAt,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.categoryName,
    required this.companyName,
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
  final bool isFeatured;
  final bool isUrgent;
  final DateTime? createdAt;
  final String? userId;
  final String? userName;
  final String? userEmail;
  final String? categoryName;
  final String? companyName;

  String? get cover => images.isEmpty ? null : images.first;

  factory ListingAdmin.fromJson(Map<String, dynamic> json) => ListingAdmin(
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
        isFeatured: asBool(json['is_featured']),
        isUrgent: asBool(json['is_urgent']),
        createdAt: asDate(json['created_at']),
        userId: asString(json['user_id']),
        userName: asString(json['user_name']),
        userEmail: asString(json['user_email']),
        categoryName: asString(json['category_name']),
        companyName: asString(json['company_name']),
      );
}

class ListingPage {
  const ListingPage({required this.items, required this.total, required this.page});

  final List<ListingAdmin> items;
  final int total;
  final int page;

  factory ListingPage.fromJson(Map<String, dynamic> json) => ListingPage(
        items: asMapList(json['listings']).map(ListingAdmin.fromJson).toList(growable: false),
        total: asInt(json['total']),
        page: asInt(json['page'], 1),
      );
}

class ListingFilters {
  const ListingFilters({
    this.query = '',
    this.status = 'all',
    this.categoryId = '',
    this.userId = '',
  });

  final String query;
  final String status;
  final String categoryId;
  final String userId;

  ListingFilters copyWith({
    String? query,
    String? status,
    String? categoryId,
    String? userId,
  }) =>
      ListingFilters(
        query: query ?? this.query,
        status: status ?? this.status,
        categoryId: categoryId ?? this.categoryId,
        userId: userId ?? this.userId,
      );

  Map<String, dynamic> toQuery({int page = 1, int limit = 30}) => {
        'q': query,
        'status': status,
        'category_id': categoryId,
        'user_id': userId,
        'page': page,
        'limit': limit,
      };

  @override
  bool operator ==(Object other) =>
      other is ListingFilters &&
      other.query == query &&
      other.status == status &&
      other.categoryId == categoryId &&
      other.userId == userId;

  @override
  int get hashCode => Object.hash(query, status, categoryId, userId);
}

class ModerationEvent {
  const ModerationEvent({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.reason,
    required this.createdAt,
    required this.actorName,
  });

  final String id;
  final String? fromStatus;
  final String? toStatus;
  final String? reason;
  final DateTime? createdAt;
  final String? actorName;

  factory ModerationEvent.fromJson(Map<String, dynamic> json) => ModerationEvent(
        id: asStringOr(json['id']),
        fromStatus: asString(json['from_status']),
        toStatus: asString(json['to_status']),
        reason: asString(json['reason']),
        createdAt: asDate(json['created_at']),
        actorName: asString(json['actor_name']),
      );
}

class ListingComplaint {
  const ListingComplaint({
    required this.id,
    required this.reason,
    required this.status,
    required this.createdAt,
    required this.moderatorComment,
    required this.moderationAction,
  });

  final String id;
  final String reason;
  final String status;
  final DateTime? createdAt;
  final String? moderatorComment;
  final String? moderationAction;

  factory ListingComplaint.fromJson(Map<String, dynamic> json) => ListingComplaint(
        id: asStringOr(json['id']),
        reason: asStringOr(json['reason']),
        status: asStringOr(json['status']),
        createdAt: asDate(json['created_at']),
        moderatorComment: asString(json['moderator_comment']),
        moderationAction: asString(json['moderation_action']),
      );
}

class ListingServiceOrder {
  const ListingServiceOrder({
    required this.id,
    required this.status,
    required this.price,
    required this.expiresAt,
    required this.serviceName,
  });

  final String id;
  final String status;
  final double? price;
  final DateTime? expiresAt;
  final String? serviceName;

  factory ListingServiceOrder.fromJson(Map<String, dynamic> json) => ListingServiceOrder(
        id: asStringOr(json['id']),
        status: asStringOr(json['status']),
        price: asDouble(json['price']),
        expiresAt: asDate(json['expires_at']),
        serviceName: asString(json['service_name']),
      );
}

class ListingDetail {
  const ListingDetail({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.price,
    required this.currency,
    required this.status,
    required this.images,
    required this.city,
    required this.district,
    required this.viewsCount,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.userBlocked,
    required this.categoryName,
    required this.companyName,
    required this.companySlug,
    required this.createdAt,
    required this.updatedAt,
    required this.phone,
    required this.hidePhone,
    required this.condition,
    required this.isFeatured,
    required this.isUrgent,
    required this.isHighlighted,
    required this.type,
    required this.videoUrl,
    required this.moderationEvents,
    required this.complaints,
    required this.serviceOrders,
  });

  final String id;
  final String title;
  final String slug;
  final String description;
  final double? price;
  final String currency;
  final String status;
  final List<String> images;
  final String? city;
  final String? district;
  final int viewsCount;
  final String? userId;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final bool userBlocked;
  final String? categoryName;
  final String? companyName;
  final String? companySlug;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? phone;
  final bool hidePhone;
  final String? condition;
  final bool isFeatured;
  final bool isUrgent;
  final bool isHighlighted;
  final String type;
  final String? videoUrl;
  final List<ModerationEvent> moderationEvents;
  final List<ListingComplaint> complaints;
  final List<ListingServiceOrder> serviceOrders;

  factory ListingDetail.fromJson(Map<String, dynamic> json) {
    final listing = asMap(json['listing']);
    return ListingDetail(
      id: asStringOr(listing['id']),
      title: asStringOr(listing['title']),
      slug: asStringOr(listing['slug']),
      description: asStringOr(listing['description']),
      price: asDouble(listing['price']),
      currency: asStringOr(listing['currency'], 'RUB'),
      status: asStringOr(listing['status']),
      images: listing['images'] is List
          ? (listing['images'] as List).map((e) => e.toString()).toList()
          : const [],
      city: asString(listing['city']),
      district: asString(listing['district']),
      viewsCount: asInt(listing['views_count']),
      userId: asString(listing['user_id']),
      userName: asString(listing['user_name']),
      userEmail: asString(listing['user_email']),
      userPhone: asString(listing['user_phone']),
      userBlocked: asBool(listing['user_blocked']),
      categoryName: asString(listing['category_name']),
      companyName: asString(listing['company_name']),
      companySlug: asString(listing['company_slug']),
      createdAt: asDate(listing['created_at']),
      updatedAt: asDate(listing['updated_at']),
      phone: asString(listing['phone']),
      hidePhone: asBool(listing['hide_phone']),
      condition: asString(listing['condition']),
      isFeatured: asBool(listing['is_featured']),
      isUrgent: asBool(listing['is_urgent']),
      isHighlighted: asBool(listing['is_highlighted']),
      type: asStringOr(listing['type'], 'regular'),
      videoUrl: asString(listing['video_url']),
      moderationEvents: asMapList(json['moderation_events'])
          .map(ModerationEvent.fromJson)
          .toList(growable: false),
      complaints:
          asMapList(json['complaints']).map(ListingComplaint.fromJson).toList(growable: false),
      serviceOrders: asMapList(json['service_orders'])
          .map(ListingServiceOrder.fromJson)
          .toList(growable: false),
    );
  }
}
