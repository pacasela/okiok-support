import '../../../core/utils/json.dart';

class Complaint {
  const Complaint({
    required this.id,
    required this.targetType,
    required this.targetUserId,
    required this.reporterId,
    required this.listingId,
    required this.reason,
    required this.status,
    required this.createdAt,
    required this.resolvedAt,
    required this.resolvedBy,
    required this.moderatorComment,
    required this.moderationAction,
    required this.reporterName,
    required this.reporterEmail,
    required this.targetEmail,
    required this.targetName,
    required this.targetListingTitle,
    required this.targetReviewText,
    required this.conversationId,
    required this.messageId,
    required this.reviewId,
    required this.storeId,
    required this.storyId,
  });

  final String id;
  final String? targetType;
  final String? targetUserId;
  final String? reporterId;
  final String? listingId;
  final String reason;
  final String status;
  final DateTime? createdAt;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final String? moderatorComment;
  final String? moderationAction;
  final String? reporterName;
  final String? reporterEmail;
  final String? targetEmail;
  final String? targetName;
  final String? targetListingTitle;
  final String? targetReviewText;
  final String? conversationId;
  final String? messageId;
  final String? reviewId;
  final String? storeId;
  final String? storyId;

  factory Complaint.fromJson(Map<String, dynamic> json) => Complaint(
        id: asStringOr(json['id']),
        targetType: asString(json['target_type']),
        targetUserId: asString(json['target_user_id']),
        reporterId: asString(json['reporter_id']),
        listingId: asString(json['listing_id'] ?? json['target_listing_id']),
        reason: asStringOr(json['reason']),
        status: asStringOr(json['status'], 'open'),
        createdAt: asDate(json['created_at']),
        resolvedAt: asDate(json['resolved_at']),
        resolvedBy: asString(json['resolved_by']),
        moderatorComment: asString(json['moderator_comment']),
        moderationAction: asString(json['moderation_action']),
        reporterName: asString(json['reporter_name']),
        reporterEmail: asString(json['reporter_email']),
        targetEmail: asString(json['target_email']),
        targetName: asString(json['target_name']),
        targetListingTitle: asString(json['target_listing_title']),
        targetReviewText: asString(json['target_review_text']),
        conversationId: asString(json['conversation_id']),
        messageId: asString(json['message_id']),
        reviewId: asString(json['review_id']),
        storeId: asString(json['store_id']),
        storyId: asString(json['story_id']),
      );
}

class ReviewComplaint {
  const ReviewComplaint({
    required this.id,
    required this.reviewId,
    required this.reporterId,
    required this.reason,
    required this.comment,
    required this.status,
    required this.resolvedAt,
    required this.resolvedBy,
    required this.createdAt,
    required this.reporterName,
    required this.reviewComment,
    required this.reviewRating,
    required this.targetName,
  });

  final String id;
  final String? reviewId;
  final String? reporterId;
  final String reason;
  final String? comment;
  final String status;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final DateTime? createdAt;
  final String? reporterName;
  final String? reviewComment;
  final int reviewRating;
  final String? targetName;

  factory ReviewComplaint.fromJson(Map<String, dynamic> json) => ReviewComplaint(
        id: asStringOr(json['id']),
        reviewId: asString(json['review_id']),
        reporterId: asString(json['reporter_id']),
        reason: asStringOr(json['reason']),
        comment: asString(json['comment']),
        status: asStringOr(json['status'], 'new'),
        resolvedAt: asDate(json['resolved_at']),
        resolvedBy: asString(json['resolved_by']),
        createdAt: asDate(json['created_at']),
        reporterName: asString(json['reporter_name']),
        reviewComment: asString(json['review_comment']),
        reviewRating: asInt(json['review_rating']),
        targetName: asString(json['target_name']),
      );
}
