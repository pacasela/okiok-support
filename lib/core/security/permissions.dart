/// Mirrors the server permission catalog (`server/permissions.js`).
///
/// The Flutter UI uses these only to hide actions the user cannot perform.
/// Every permission is re-checked on the server: the client is never trusted.
abstract final class Permission {
  static const ticketsViewAll = 'tickets.view_all';
  static const ticketsAssign = 'tickets.assign';
  static const ticketsTransfer = 'tickets.transfer';
  static const ticketsPriority = 'tickets.priority';
  static const ticketsClose = 'tickets.close';
  static const ticketsInternalNote = 'tickets.internal_note';

  static const usersView = 'users.view';
  static const usersMessage = 'users.message';
  static const usersBan = 'users.ban';
  static const usersManage = 'users.manage';

  static const listingsView = 'listings.view';
  static const listingsModerate = 'listings.moderate';
  static const listingsDelete = 'listings.delete';

  static const paymentsView = 'payments.view';
  static const paymentsManual = 'payments.manual';

  static const adminRequestsCreate = 'admin_requests.create';
  static const adminRequestsReview = 'admin_requests.review';

  static const moderationView = 'moderation.view';
  static const moderationAct = 'moderation.act';

  static const staffManage = 'staff.manage';
  static const staffStats = 'staff.stats';
  static const auditView = 'audit.view';

  static const all = <String>{
    ticketsViewAll,
    ticketsAssign,
    ticketsTransfer,
    ticketsPriority,
    ticketsClose,
    ticketsInternalNote,
    usersView,
    usersMessage,
    usersBan,
    usersManage,
    listingsView,
    listingsModerate,
    listingsDelete,
    paymentsView,
    paymentsManual,
    adminRequestsCreate,
    adminRequestsReview,
    moderationView,
    moderationAct,
    staffManage,
    staffStats,
    auditView,
  };

  static const labels = <String, String>{
    ticketsViewAll: 'Просмотр всех обращений',
    ticketsAssign: 'Назначение обращений',
    ticketsTransfer: 'Передача обращений',
    ticketsPriority: 'Изменение приоритета',
    ticketsClose: 'Закрытие обращений',
    ticketsInternalNote: 'Внутренние заметки',
    usersView: 'Просмотр пользователей',
    usersMessage: 'Сообщения пользователям',
    usersBan: 'Блокировка пользователей',
    usersManage: 'Управление аккаунтами',
    listingsView: 'Просмотр объявлений',
    listingsModerate: 'Модерация объявлений',
    listingsDelete: 'Удаление объявлений',
    paymentsView: 'Просмотр платежей',
    paymentsManual: 'Ручные финансовые операции',
    adminRequestsCreate: 'Создание запросов администратору',
    adminRequestsReview: 'Согласование запросов',
    moderationView: 'Просмотр жалоб',
    moderationAct: 'Действия по жалобам',
    staffManage: 'Управление сотрудниками',
    staffStats: 'Статистика сотрудников',
    auditView: 'Журнал действий',
  };

  static const operatorDefaults = <String>{
    ticketsAssign,
    ticketsPriority,
    ticketsClose,
    ticketsInternalNote,
    usersView,
    usersMessage,
    usersBan,
    listingsView,
    listingsModerate,
    paymentsView,
    adminRequestsCreate,
    moderationView,
    moderationAct,
  };

  static const seniorOperatorDefaults = <String>{
    ...operatorDefaults,
    ticketsViewAll,
    ticketsTransfer,
    staffStats,
  };

  /// Mirrors the server role defaults (UI preview only).
  static Set<String> defaultsForRole(String role) => switch (role) {
        'admin' => const {'*'},
        'senior_operator' => seniorOperatorDefaults,
        'operator' => operatorDefaults,
        _ => const {},
      };
}
