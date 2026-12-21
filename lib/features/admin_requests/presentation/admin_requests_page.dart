import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../data/admin_request_models.dart';
import '../data/admin_requests_providers.dart';
import 'widgets/admin_request_tile.dart';

class AdminRequestsPage extends ConsumerStatefulWidget {
  const AdminRequestsPage({super.key});

  @override
  ConsumerState<AdminRequestsPage> createState() => _AdminRequestsPageState();
}

class _AdminRequestsPageState extends ConsumerState<AdminRequestsPage> {
  final _scroll = ScrollController();
  final List<AdminRequest> _items = [];
  AdminRequestFilters _filters = const AdminRequestFilters();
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
      final result = await ref
          .read(adminRequestsRepositoryProvider)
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

  void _apply(AdminRequestFilters filters) {
    setState(() => _filters = filters);
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Запросы администратору')),
      body: Column(
        children: [
          OkiFilterRow(
            children: [
              for (final option in const [
                ('pending', 'Ожидают'),
                ('all', 'Все'),
                ('executed', 'Выполненные'),
                ('rejected', 'Отклонённые'),
                ('failed', 'Ошибки'),
              ])
                OkiFilterChip(
                  label: option.$2,
                  selected: _filters.status == option.$1,
                  onTap: () => _apply(_filters.copyWith(status: option.$1)),
                ),
              OkiFilterChip(
                label: 'Мои',
                selected: _filters.mine,
                onTap: () => _apply(_filters.copyWith(mine: !_filters.mine)),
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
    if (_loading) return const OkiSkeletonList();
    if (_error != null && _items.isEmpty) {
      return OkiErrorView(
        message: errorMessage(_error!),
        onRetry: () => _load(reset: true),
      );
    }
    if (_items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          OkiEmptyState(
            title: 'Запросов нет',
            message: 'Запросы администратору создаются из карточки обращения',
            icon: Icons.gavel_rounded,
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
        OkiSpacing.xxl,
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
                  : Text('Показано ${_items.length} из $_total',
                      style: context.texts.bodySmall),
            ),
          );
        }
        final request = _items[index];
        return AdminRequestTile(
          request: request,
          onTap: () async {
            await context.push(Routes.adminRequest(request.id));
            if (mounted) _load(reset: true);
          },
        );
      },
    );
  }
}
