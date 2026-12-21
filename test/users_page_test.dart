import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:okiok_support/core/theme/app_theme.dart';
import 'package:okiok_support/features/users/data/user_models.dart';
import 'package:okiok_support/features/users/data/users_providers.dart';
import 'package:okiok_support/features/users/data/users_repository.dart';
import 'package:okiok_support/features/users/presentation/users_page.dart';

class _FakeUsersRepository implements UsersRepository {
  _FakeUsersRepository(this.page);

  final UserSearchPage page;
  String? lastQuery;

  @override
  Future<UserSearchPage> list({String query = '', int page = 1, int limit = 30}) async {
    lastQuery = query;
    return this.page;
  }

  @override
  Future<List<UserSearchResult>> search(String query, {int limit = 20}) async =>
      page.items;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserSearchResult _user(String id, String name, String email) => UserSearchResult.fromJson({
      'id': id,
      'name': name,
      'email': email,
      'role': 'user',
    });

void main() {
  testWidgets('users list loads immediately without a search query', (tester) async {
    final repo = _FakeUsersRepository(
      UserSearchPage(
        items: [
          _user('u1', 'Анна Петрова', 'anna@example.com'),
          _user('u2', 'Иван Сидоров', 'ivan@example.com'),
        ],
        total: 2,
        page: 1,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [usersRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: buildOkiTheme(Brightness.light),
          home: const UsersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repo.lastQuery, '');
    expect(find.text('Последние пользователи'), findsOneWidget);
    expect(find.text('Анна Петрова'), findsOneWidget);
    expect(find.text('Иван Сидоров'), findsOneWidget);
    expect(find.text('Показано 2 из 2'), findsOneWidget);
  });

  testWidgets('users search sends the typed query after debounce', (tester) async {
    final repo = _FakeUsersRepository(
      const UserSearchPage(items: [], total: 0, page: 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [usersRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: buildOkiTheme(Brightness.light),
          home: const UsersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'anna');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(repo.lastQuery, 'anna');
    expect(find.text('Результаты поиска'), findsOneWidget);
    expect(find.text('Пользователь не найден'), findsOneWidget);
  });
}
