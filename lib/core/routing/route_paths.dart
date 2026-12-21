/// Central route table: no stringly-typed paths scattered across screens.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/';
  static const tickets = '/tickets';
  static const ticketNew = '/tickets/new';
  static const users = '/users';
  static const listings = '/listings';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const moderation = '/moderation';
  static const payments = '/payments';
  static const adminRequests = '/admin-requests';
  static const adminRequestNew = '/admin-requests/new';
  static const staff = '/staff';
  static const audit = '/audit';
  static const staffStats = '/staff-stats';

  static String ticket(String id) => '/tickets/$id';
  static String user(String id) => '/users/$id';
  static String listing(String id) => '/listings/$id';
  static String payment(String id) => '/payments/$id';
  static String adminRequest(String id) => '/admin-requests/$id';
}
