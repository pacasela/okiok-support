import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../../tickets/data/ticket_models.dart';
import '../../tickets/data/tickets_providers.dart';
import '../../tickets/presentation/widgets/ticket_tile.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage> {
  final _search = TextEditingController();
  final _debouncer = Debouncer();
  final _scroll = ScrollController();
  final List<Ticket> _items = [];

  TicketFilters _filters = const TicketFilters();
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
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 320) {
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
      final result = await ref
          .read(ticketsRepositoryProvider)
          .list(_filters, page: reset ? 1 : _page + 1);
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

  void _applyFilters(TicketFilters filters) {
    setState(() => _filters = filters);
    _load(reset: true);
  }

  Future<void> _openFilterSheet() async {
    final result = await showOkiSheet<TicketFilters>(
      context,
      (sheetContext) => _FilterSheet(filters: _filters),
    );
    if (result != null) _applyFilters(result);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final hasExtraFilters = _filters.priority != 'all' ||
        _filters.category != 'all' ||
        _filters.sort != 'queue';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Обращения'),
        actions: [
          IconButton(
            tooltip: 'Фильтры',
            onPressed: _openFilterSheet,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.tune_rounded),
                if (hasExtraFilters)
                  Positioned(
                    right: -2,
                    top: 0,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(Routes.ticketNew),
        tooltip: 'Создать обращение',
        child: const Icon(Icons.add_comment_outlined),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(OkiSpacing.lg, 0, OkiSpacing.lg, OkiSpacing.sm),
            child: OkiSearchField(
              controller: _search,
              hint: 'Номер тикета, тема, имя, email, телефон',
              onChanged: (value) => _debouncer.run(() {
                _applyFilters(_filters.copyWith(query: value.trim()));
              }),
              onClear: () {
                _search.clear();
                _applyFilters(_filters.copyWith(query: ''));
              },
            ),
          ),
          OkiFilterRow(
            children: [
              for (final option in const [
                ('active', 'Активные'),
                ('new', 'Новые'),
                ('in_progress', 'В работе'),
                ('waiting_user', 'Ожидают'),
                ('waiting_admin', 'Ждут админа'),
                ('resolved', 'Решённые'),
                ('all', 'Все'),
              ])
                OkiFilterChip(
                  label: option.$2,
                  selected: _filters.status == option.$1,
                  onTap: () => _applyFilters(_filters.copyWith(status: option.$1)),
                ),
              OkiFilterChip(
                label: 'Мои',
                selected: _filters.assigned == 'me',
                onTap: () => _applyFilters(
                  _filters.copyWith(assigned: _filters.assigned == 'me' ? 'all' : 'me'),
                ),
              ),
              OkiFilterChip(
                label: 'Просроченные',
                selected: _filters.overdue,
                color: c.error,
                onTap: () => _applyFilters(_filters.copyWith(overdue: !_filters.overdue)),
              ),
              OkiFilterChip(
                label: 'Срочные',
                selected: _filters.urgent,
                color: c.error,
                onTap: () => _applyFilters(_filters.copyWith(urgent: !_filters.urgent)),
              ),
            ],
          ),
          const SizedBox(height: OkiSpacing.sm),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: _buildList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const OkiSkeletonList(count: 7);
    if (_error != null && _items.isEmpty) {
      return OkiErrorView(
        message: errorMessage(_error!),
        onRetry: () => _load(reset: true),
      );
    }
    if (_items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 60),
          OkiEmptyState(
            title: 'Обращений не найдено',
            message: 'Измените фильтры или строку поиска',
            icon: Icons.support_agent_rounded,
          ),
        ],
      );
    }
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(
        OkiSpacing.lg,
        OkiSpacing.xs,
        OkiSpacing.lg,
        100,
      ),
      itemCount: _items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: OkiSpacing.md),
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
        final ticket = _items[index];
        return TicketTile(
          ticket: ticket,
          onTap: () async {
            await context.push(Routes.ticket(ticket.id));
            if (mounted) _load(reset: true);
          },
        );
      },
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.filters});

  final TicketFilters filters;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _priority = widget.filters.priority;
  late String _category = widget.filters.category;
  late String _sort = widget.filters.sort;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const OkiSheetHeader(title: 'Фильтры обращений'),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OkiSpacing.lg,
            0,
            OkiSpacing.lg,
            OkiSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OkiLabeledField(
                label: 'Приоритет',
                child: Wrap(
                  spacing: OkiSpacing.sm,
                  runSpacing: OkiSpacing.sm,
                  children: [
                    for (final item in const [
                      ('all', 'Все'),
                      ('low', 'Низкий'),
                      ('normal', 'Обычный'),
                      ('high', 'Высокий'),
                      ('urgent', 'Критический'),
                    ])
                      OkiFilterChip(
                        label: item.$2,
                        selected: _priority == item.$1,
                        onTap: () => setState(() => _priority = item.$1),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: OkiSpacing.lg),
              OkiLabeledField(
                label: 'Категория',
                child: Wrap(
                  spacing: OkiSpacing.sm,
                  runSpacing: OkiSpacing.sm,
                  children: [
                    for (final item in const [
                      ('all', 'Все'),
                      ('general', 'Общее'),
                      ('payments', 'Платежи'),
                      ('listings', 'Объявления'),
                      ('account', 'Аккаунт'),
                      ('moderation', 'Модерация'),
                      ('technical', 'Техническая'),
                    ])
                      OkiFilterChip(
                        label: item.$2,
                        selected: _category == item.$1,
                        onTap: () => setState(() => _category = item.$1),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: OkiSpacing.lg),
              OkiLabeledField(
                label: 'Сортировка',
                child: Wrap(
                  spacing: OkiSpacing.sm,
                  runSpacing: OkiSpacing.sm,
                  children: [
                    for (final item in const [
                      ('queue', 'Очередь'),
                      ('priority', 'Приоритет'),
                      ('newest', 'Сначала новые'),
                      ('oldest', 'Сначала старые'),
                      ('updated', 'По активности'),
                    ])
                      OkiFilterChip(
                        label: item.$2,
                        selected: _sort == item.$1,
                        onTap: () => setState(() => _sort = item.$1),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: OkiSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _priority = 'all';
                          _category = 'all';
                          _sort = 'queue';
                        });
                      },
                      child: const Text('Сбросить'),
                    ),
                  ),
                  const SizedBox(width: OkiSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(
                        widget.filters.copyWith(
                          priority: _priority,
                          category: _category,
                          sort: _sort,
                        ),
                      ),
                      child: const Text('Применить'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ],
    );
  }
}
