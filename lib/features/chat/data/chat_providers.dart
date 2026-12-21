import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';

/// Authenticated bytes of a staff-only attachment (internal notes).
final privateAttachmentProvider = FutureProvider.family<Uint8List, String>(
  (ref, attachmentId) =>
      ref.watch(apiClientProvider).getBytes('/support/attachments/$attachmentId'),
);
