import '../../../core/utils/json.dart';

class Attachment {
  const Attachment({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.mimeType,
    required this.size,
    required this.isPrivate,
  });

  final String id;
  final String filePath;
  final String fileName;
  final String mimeType;
  final int size;
  final bool isPrivate;

  bool get isImage => mimeType.startsWith('image/');

  factory Attachment.fromJson(Map<String, dynamic> json) => Attachment(
        id: asStringOr(json['id']),
        filePath: asStringOr(json['file_path']),
        fileName: asStringOr(json['file_name'], 'Файл'),
        mimeType: asStringOr(json['mime_type']),
        size: asInt(json['size']),
        isPrivate: asBool(json['is_private']) ||
            asStringOr(json['file_path']).startsWith('private/'),
      );
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderType,
    required this.body,
    required this.isInternal,
    required this.createdAt,
    required this.readAt,
    required this.senderName,
    required this.senderAvatar,
    required this.attachments,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String senderType;
  final String body;
  final bool isInternal;
  final DateTime? createdAt;
  final DateTime? readAt;
  final String senderName;
  final String? senderAvatar;
  final List<Attachment> attachments;

  bool get isStaff => senderType == 'admin';

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: asStringOr(json['id']),
        conversationId: asStringOr(json['conversation_id']),
        senderId: asStringOr(json['sender_id']),
        senderType: asStringOr(json['sender_type'], 'user'),
        body: asStringOr(json['body']),
        isInternal: asBool(json['is_internal']),
        createdAt: asDate(json['created_at']),
        readAt: asDate(json['read_at']),
        senderName: asStringOr(json['sender_name']),
        senderAvatar: asString(json['sender_avatar']),
        attachments: asMapList(json['attachments'])
            .map(Attachment.fromJson)
            .toList(growable: false),
      );
}

class QuickMessage {
  const QuickMessage({required this.id, required this.title, required this.text});

  final String id;
  final String title;
  final String text;

  factory QuickMessage.fromJson(Map<String, dynamic> json) => QuickMessage(
        id: asStringOr(json['id']),
        title: asStringOr(json['title']),
        text: asStringOr(json['text']),
      );
}
