import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../../core/widgets/oki_image.dart';
import '../data/user_models.dart';
import '../data/users_providers.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  final _search = TextEditingController();
  final _debouncer = Debouncer();
  final _scroll = ScrollController();
  final List<UserSearchResult> _items = [];

  String _query = '';
  int _page = 1;
  int _total = 0;
  int _requestId = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  Object? _error;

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
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 280) {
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
      final result = await ref.read(usersRepositoryProvider).list(
            query: _query,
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

  void _onQueryChanged(String value) {
    _debouncer.run(() {
      _query = value.trim();
      _load(reset: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Scaffold(
      appBar: AppBar(title: const Text('Пользователи')),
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
              hint: 'ID, телефон, email, имя или логин',
              onChanged: _onQueryChanged,
              onClear: () {
                _search.clear();
                _query = '';
                _load(reset: true);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OkiSpacing.lg,
              0,
              OkiSpacing.lg,
              OkiSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _query.isEmpty ? 'Последние пользователи' : 'Результаты поиска',
                    style: context.texts.labelMedium?.copyWith(color: c.muted),
                  ),
                ),
                if (!_loading)
                  Text(
                    '$_total',
                    style: context.texts.labelMedium?.copyWith(color: c.muted),
                  ),
              ],
            ),
          ),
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
        children: [
          const SizedBox(height: 60),
          OkiEmptyState(
            title: _query.isEmpty ? 'Пользователей нет' : 'Пользователь не найден',
            message: _query.isEmpty
                ? 'В системе пока нет зарегистрированных пользователей'
                : 'Проверьте ID, телефон или email',
            icon: Icons.person_off_outlined,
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
                  : Text(
                      'Показано ${_items.length} из $_total',
                      style: context.texts.bodySmall,
                    ),
            ),
          );
        }
        final user = _items[index];
        return OkiCard(
          onTap: () => context.push(Routes.user(user.id)),
          padding: const EdgeInsets.all(OkiSpacing.md),
          child: Row(
            children: [
              OkiAvatar(imageUrl: user.avatar, name: user.name, size: 40),
              const SizedBox(width: OkiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name.isEmpty ? user.email : user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.texts.titleSmall,
                          ),
                        ),
                        const SizedBox(width: 6),
                        OkiStatusChip(
                          user.role,
                          label: Labels.roleOf(user.role),
                          kind: OkiStatusKind.generic,
                          dense: true,
                        ),
                        if (user.isBlocked) ...[
                          const SizedBox(width: 4),
                          OkiChip(
                            label: 'Блок',
                            foreground: context.oki.error,
                            background: context.oki.errorBg,
                            dense: true,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.email}${user.phone != null ? ' · ${user.phone}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall?.copyWith(color: context.oki.muted),
                    ),
                    Text(
                      'Баланс ${formatMoney(user.balance)} · с ${formatDate(user.createdAt)}',
                      style: context.texts.labelSmall?.copyWith(color: context.oki.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: context.oki.muted),
            ],
          ),
        );
      },
    );
  }
}
