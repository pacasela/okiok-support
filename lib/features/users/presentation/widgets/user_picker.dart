import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/widgets/oki_card.dart';
import '../../../../core/widgets/oki_feedback.dart';
import '../../../../core/widgets/oki_fields.dart';
import '../../../../core/widgets/oki_image.dart';
import '../../data/user_models.dart';
import '../../data/users_providers.dart';

/// Search-and-select control used wherever a staff action targets a user.
class UserPicker extends ConsumerStatefulWidget {
  const UserPicker({
    super.key,
    this.initialUser,
    this.initialUserId,
    required this.onSelected,
    this.label = 'Пользователь',
  });

  final UserSearchResult? initialUser;
  final String? initialUserId;
  final ValueChanged<UserSearchResult> onSelected;
  final String label;

  @override
  ConsumerState<UserPicker> createState() => _UserPickerState();
}

class _UserPickerState extends ConsumerState<UserPicker> {
  final _search = TextEditingController();
  final _debouncer = Debouncer();
  UserSearchResult? _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.initialUser;
    if (_selected != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onSelected(_selected!));
    } else if (widget.initialUserId != null && widget.initialUserId!.isNotEmpty) {
      _loadInitial(widget.initialUserId!);
    }
  }

  Future<void> _loadInitial(String id) async {
    try {
      final results = await ref.read(usersRepositoryProvider).search(id);
      final matches = results.where((r) => r.id == id);
      final match = matches.isNotEmpty ? matches.first : (results.isNotEmpty ? results.first : null);
      if (match != null && mounted) {
        setState(() => _selected = match);
        widget.onSelected(match);
      }
    } catch (_) {
      // The user can still search manually.
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    if (_selected != null) {
      final user = _selected!;
      return OkiCard(
        padding: const EdgeInsets.all(OkiSpacing.md),
        child: Row(
          children: [
            OkiAvatar(imageUrl: user.avatar, name: user.name, size: 36),
            const SizedBox(width: OkiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name.isEmpty ? 'Пользователь' : user.name,
                    style: context.texts.titleSmall,
                  ),
                  Text(
                    '${user.email}${user.phone != null ? ' · ${user.phone}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _selected = null;
                _query = '';
                _search.clear();
              }),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: const Text('Изменить'),
            ),
          ],
        ),
      );
    }

    final results = _query.trim().length >= 2
        ? ref.watch(userSearchProvider(_query.trim()))
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OkiLabeledField(
          label: widget.label,
          child: OkiSearchField(
            controller: _search,
            hint: 'ID, телефон, email, имя или логин',
            onChanged: (value) => _debouncer.run(() => setState(() => _query = value)),
            onClear: () {
              _search.clear();
              setState(() => _query = '');
            },
          ),
        ),
        if (results != null)
          results.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: OkiLoading(),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                errorMessage(error),
                style: context.texts.bodySmall?.copyWith(color: c.error),
              ),
            ),
            data: (users) => users.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Пользователь не найден',
                      style: context.texts.bodySmall?.copyWith(color: c.muted),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.only(top: 6),
                    constraints: const BoxConstraints(maxHeight: 260),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(OkiRadii.md),
                      border: Border.all(color: c.outline.withValues(alpha: 0.5)),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: users.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: c.outline.withValues(alpha: 0.3),
                      ),
                      itemBuilder: (_, index) {
                        final user = users[index];
                        return ListTile(
                          dense: true,
                          leading: OkiAvatar(
                            imageUrl: user.avatar,
                            name: user.name,
                            size: 30,
                          ),
                          title: Text(
                            user.name.isEmpty ? user.email : user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${user.email}${user.phone != null ? ' · ${user.phone}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: user.isBlocked
                              ? Icon(Icons.block_rounded, size: 16, color: c.error)
                              : null,
                          onTap: () {
                            setState(() => _selected = user);
                            widget.onSelected(user);
                          },
                        );
                      },
                    ),
                  ),
          ),
      ],
    );
  }
}
