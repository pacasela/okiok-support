import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/security/permissions.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../data/staff_models.dart';
import '../data/staff_providers.dart';

class AuditLogPage extends ConsumerStatefulWidget {
  const AuditLogPage({super.key});

  @override
  ConsumerState<AuditLogPage> createState() => _AuditLogPageState();
}

class _AuditLogPageState extends ConsumerState<AuditLogPage> {
  final _search = TextEditingController();
  final _debouncer = Debouncer();
  final _scroll = ScrollController();
  final List<AuditEntry> _items = [];
  String _action = '';
  String _entityType = '';
  int _page = 1;
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  Object? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _search.dispose();
    _debouncer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 260) {
      _load(reset: false);
    }
  }

  Future<void> _load({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _page = 1;
        _hasMore = true;
        _loadingMore = false;
      });
    } else {
      if (_loadingMore || !_hasMore || _loading) return;
      setState(() => _loadingMore = true);
    }
    final requestId = ++_requestId;
    try {
      final result = await ref.read(staffRepositoryProvider).audit(
            action: _action,
            entityType: _entityType,
            page: reset ? 1 : _page + 1,
          );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        if (reset) {
          _items
            ..clear()
            ..addAll(result.items);
          _page = 1;
        } else {
          _items.addAll(result.items);
          _page += 1;
        }
        _total = result.total;
        _hasMore = _items.length < result.total && result.items.isNotEmpty;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed = ref.watch(permissionCheckerProvider)(Permission.auditView);
    if (!allowed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Журнал действий')),
        body: const OkiEmptyState(
          title: 'Нет доступа',
          message: 'Журнал доступен администраторам',
          icon: Icons.lock_outline_rounded,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Журнал действий'),
        actions: [
          IconButton(
            onPressed: () => _load(reset: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OkiSpacing.lg,
              0,
              OkiSpacing.lg,
              OkiSpacing.sm,
            ),
            child: OkiSearchField(
              controller: _search,
              hint: 'Действие, например ticket.assign',
              onChanged: (value) => _debouncer.run(() {
                _action = value.trim();
                _load(reset: true);
              }),
              onClear: () {
                _search.clear();
                _action = '';
                _load(reset: true);
              },
            ),
          ),
          OkiFilterRow(
            children: [
              for (final option in const [
                ('', 'Все'),
                ('ticket', 'Тикеты'),
                ('user', 'Пользователи'),
                ('listing', 'Объявления'),
                ('payment', 'Платежи'),
                ('admin_request', 'Запросы'),
                ('staff', 'Сотрудники'),
              ])
                OkiFilterChip(
                  label: option.$2,
                  selected: _entityType == option.$1,
                  onTap: () {
                    setState(() => _entityType = option.$1);
                    _load(reset: true);
                  },
                ),
            ],
          ),
          const SizedBox(height: OkiSpacing.sm),
          Expanded(
            child: _loading
                ? const OkiSkeletonList()
                : _error != null && _items.isEmpty
                    ? OkiErrorView(
                        message: errorMessage(_error!),
                        onRetry: () => _load(reset: true),
                      )
                    : _items.isEmpty
                        ? const OkiEmptyState(
                            title: 'Записей нет',
                            icon: Icons.history_rounded,
                          )
                        : ListView.separated(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(
                              OkiSpacing.lg,
                              0,
                              OkiSpacing.lg,
                              OkiSpacing.xxl,
                            ),
                            itemCount: _items.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: OkiSpacing.sm),
                            itemBuilder: (context, index) {
                              if (index == _items.length) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: OkiSpacing.md),
                                  child: Center(
                                    child: _loadingMore
                                        ? const OkiLoading()
                                        : Text(
                                            'Показано ${_items.length} из $_total',
                                            style: context.texts.bodySmall,
                                          ),
                                  ),
                                );
                              }
                              final entry = _items[index];
                              return OkiCard(
                                padding: const EdgeInsets.all(OkiSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            entry.action,
                                            style: context.texts.labelLarge?.copyWith(
                                              color: context.oki.primary,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          formatDateTime(entry.createdAt),
                                          style: context.texts.labelSmall?.copyWith(
                                            color: context.oki.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${entry.actorName ?? 'Система'} · ${Labels.roleOf(entry.actorRole ?? '')}',
                                      style: context.texts.bodySmall?.copyWith(
                                        color: context.oki.muted,
                                      ),
                                    ),
                                    if (entry.entityType != null)
                                      Text(
                                        '${entry.entityType}${entry.entityId != null ? ': ${entry.entityId}' : ''}',
                                        style: context.texts.bodySmall,
                                      ),
                                    if (entry.details.isNotEmpty)
                                      Text(
                                        entry.details.entries
                                            .where((e) => e.value != null)
                                            .map((e) => '${e.key}: ${e.value}')
                                            .join(' · '),
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.texts.bodySmall,
                                      ),
                                    if (entry.ip != null)
                                      Text(
                                        'IP ${entry.ip}',
                                        style: context.texts.labelSmall?.copyWith(
                                          color: context.oki.muted,
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
