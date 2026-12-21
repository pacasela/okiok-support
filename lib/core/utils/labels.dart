/// Russian labels for statuses shared by tickets, payments, listings,
/// admin requests and complaints.
abstract final class Labels {
  static const ticketStatus = <String, String>{
    'new': 'Новое',
    'open': 'Открыто',
    'in_progress': 'В работе',
    'answered': 'Ожидает пользователя',
    'waiting_user': 'Ожидает пользователя',
    'waiting_admin': 'Ожидает администратора',
    'resolved': 'Решено',
    'closed': 'Закрыто',
  };

  static const priority = <String, String>{
    'low': 'Низкий',
    'normal': 'Обычный',
    'high': 'Высокий',
    'urgent': 'Критический',
  };

  static const adminRequest = <String, String>{
    'pending': 'Ожидает решения',
    'executing': 'Выполняется',
    'approved': 'Одобрено',
    'rejected': 'Отклонено',
    'executed': 'Выполнено',
    'failed': 'Ошибка',
    'cancelled': 'Отменено',
  };

  static const adminAction = <String, String>{
    'refund_payment': 'Возврат платежа',
    'payment_status_change': 'Изменение статуса платежа',
    'balance_credit': 'Начисление на баланс',
    'balance_debit': 'Списание с баланса',
    'unblock_account': 'Разблокировка аккаунта',
    'other': 'Другое действие',
  };

  static const payment = <String, String>{
    'pending': 'Ожидает',
    'paid': 'Оплачен',
    'failed': 'Ошибка',
    'canceled': 'Отменён',
    'refunded': 'Возвращён',
  };

  static const listing = <String, String>{
    'pending': 'На модерации',
    'active': 'Активно',
    'boosted': 'Продвинуто',
    'completed': 'Завершено',
    'draft': 'Черновик',
    'blocked': 'Заблокировано',
    'rejected': 'Отклонено',
  };

  static const complaint = <String, String>{
    'open': 'Открыта',
    'resolved': 'Обработана',
    'new': 'Новая',
    'reviewing': 'На проверке',
    'dismissed': 'Отклонена',
    'hidden': 'Скрыто',
    'deleted': 'Удалено',
  };

  static const role = <String, String>{
    'user': 'Пользователь',
    'business': 'Бизнес',
    'operator': 'Оператор',
    'senior_operator': 'Старший оператор',
    'admin': 'Администратор',
  };

  static String ticket(String status) => ticketStatus[status] ?? status;
  static String priorityOf(String p) => priority[p] ?? p;
  static String request(String s) => adminRequest[s] ?? s;
  static String action(String s) => adminAction[s] ?? s;
  static String paymentOf(String s) => payment[s] ?? s;
  static String listingOf(String s) => listing[s] ?? s;
  static String complaintOf(String s) => complaint[s] ?? s;
  static String roleOf(String s) => role[s] ?? s;
}
