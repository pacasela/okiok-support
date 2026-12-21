import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/tokens.dart';
import '../utils/urls.dart';

/// Network image with skeleton placeholder and graceful fallback.
class OkiImage extends ConsumerWidget {
  const OkiImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oki;
    final url = ref.watch(mediaUrlResolverProvider)(path);
    final fallback = Container(
      width: width,
      height: height,
      color: c.surfaceContainer,
      alignment: Alignment.center,
      child: Icon(Icons.image_outlined, color: c.muted, size: 22),
    );
    if (url.isEmpty) return _wrap(fallback);
    return _wrap(
      CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => Container(
          width: width,
          height: height,
          color: c.surfaceContainer,
        ),
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }

  Widget _wrap(Widget child) {
    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }
}

class OkiAvatar extends StatelessWidget {
  const OkiAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 40,
    this.isOnline,
  });

  final String? imageUrl;
  final String? name;
  final double size;
  final bool? isOnline;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final initials = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.substring(0, 1).toUpperCase())
        .join();
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.circle,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: (imageUrl != null && imageUrl!.isNotEmpty)
          ? OkiImage(imageUrl!, width: size, height: size, fit: BoxFit.cover)
          : Text(
              initials.isEmpty ? '?' : initials,
              style: TextStyle(
                color: c.onPrimaryContainer,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.34,
              ),
            ),
    );
    if (isOnline == null) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: size * 0.28,
            height: size * 0.28,
            decoration: BoxDecoration(
              color: isOnline! ? c.success : c.outline,
              shape: BoxShape.circle,
              border: Border.all(color: c.surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
