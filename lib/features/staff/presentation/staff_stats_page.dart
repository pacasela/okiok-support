import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../data/staff_providers.dart';

class StaffStatsPage extends ConsumerWidget {
  const StaffStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(staffStatsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика сотрудников'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(staffStatsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: stats.when(
        loading: () => const OkiSkeletonList(),
        error: (error, _) => OkiErrorView(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(staffStatsProvider),
        ),
        data: (rows) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            OkiSpacing.lg,
            OkiSpacing.sm,
            OkiSpacing.lg,
            OkiSpacing.xxl,
          ),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
          itemBuilder: (_, index) {
            final row = rows[index];
            final c = context.oki;
            return OkiCard(
              padding: const EdgeInsets.all(OkiSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(row.name, style: context.texts.titleSmall),
                      ),
                      OkiChip(
                        label: Labels.roleOf(row.role),
                        foreground: c.onPrimaryContainer,
                        background: c.primaryContainer,
                        dense: true,
                      ),
                    ],
                  ),
                  Text(
                    row.email,
                    style: context.texts.bodySmall?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: OkiSpacing.sm),
                  Wrap(
                    spacing: OkiSpacing.sm,
                    runSpacing: OkiSpacing.sm,
                    children: [
                      _Stat(label: 'Назначено', value: '${row.assigned}'),
                      _Stat(label: 'Решено', value: '${row.resolved}', accent: c.success),
                      _Stat(label: 'В работе', value: '${row.openNow}', accent: c.warning),
                      _Stat(label: 'Первый ответ', value: '${row.avgFirstResponseMin} мин'),
                      _Stat(label: 'Решение', value: '${row.avgResolutionMin} мин'),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.accent});

  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.surfaceLow,
        borderRadius: BorderRadius.circular(OkiRadii.sm),
      ),
      child: Text(
        '$label: $value',
        style: context.texts.labelSmall?.copyWith(
          color: accent ?? c.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
