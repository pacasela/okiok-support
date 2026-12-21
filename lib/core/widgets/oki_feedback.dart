import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../theme/tokens.dart';

String errorMessage(Object error) {
  if (error is ApiException) return error.message;
  final text = error.toString();
  return text.startsWith('Exception: ') ? text.substring(11) : text;
}

void showOkiToast(BuildContext context, String message, {bool error = false}) {
  final c = context.oki;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? c.error : null,
        duration: Duration(seconds: error ? 4 : 2),
      ),
    );
}

class OkiLoading extends StatelessWidget {
  const OkiLoading({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: c.primary),
          ),
          if (message != null) ...[
            const SizedBox(height: OkiSpacing.md),
            Text(message!, style: context.texts.bodySmall?.copyWith(color: c.muted)),
          ],
        ],
      ),
    );
  }
}

class OkiErrorView extends StatelessWidget {
  const OkiErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(OkiSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.errorBg, shape: BoxShape.circle),
              child: Icon(Icons.cloud_off_rounded, color: c.error, size: 28),
            ),
            const SizedBox(height: OkiSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.texts.bodyMedium?.copyWith(color: c.text),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: OkiSpacing.lg),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Повторить'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class OkiEmptyState extends StatelessWidget {
  const OkiEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(OkiSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.surfaceContainer, shape: BoxShape.circle),
              child: Icon(icon, color: c.muted, size: 30),
            ),
            const SizedBox(height: OkiSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.texts.titleMedium?.copyWith(color: c.text),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: context.texts.bodySmall?.copyWith(color: c.muted),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: OkiSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Pulsing placeholder block.
class OkiSkeleton extends StatefulWidget {
  const OkiSkeleton({super.key, this.width, this.height = 14, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  State<OkiSkeleton> createState() => _OkiSkeletonState();
}

class _OkiSkeletonState extends State<OkiSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(c.surfaceContainer, c.surfaceHigh, _controller.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

class OkiSkeletonList extends StatelessWidget {
  const OkiSkeletonList({
    super.key,
    this.count = 6,
    this.padding = const EdgeInsets.all(OkiSpacing.lg),
  });

  final int count;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: count,
      separatorBuilder: (context, index) => const SizedBox(height: OkiSpacing.md),
      itemBuilder: (context, index) => const Row(
        children: [
          OkiSkeleton(width: 40, height: 40, radius: 20),
          SizedBox(width: OkiSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OkiSkeleton(width: 180),
                SizedBox(height: 8),
                OkiSkeleton(width: 120, height: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
