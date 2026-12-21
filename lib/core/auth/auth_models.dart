/// Authenticated staff member returned by `GET /api/support/me`.
class StaffUser {
  const StaffUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.avatar,
    this.businessName,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? avatar;
  final String? businessName;

  bool get isAdmin => role == 'admin';
  bool get isSenior => role == 'senior_operator';
  bool get isOperator => role == 'operator';

  String get roleLabel => switch (role) {
        'admin' => 'Администратор',
        'senior_operator' => 'Старший оператор',
        'operator' => 'Оператор',
        _ => role,
      };

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters(1).toUpperCase();
    return (parts.first.characters(1) + parts[1].characters(1)).toUpperCase();
  }

  factory StaffUser.fromJson(Map<String, dynamic> json) => StaffUser(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        role: json['role']?.toString() ?? 'user',
        phone: json['phone']?.toString(),
        avatar: json['avatar']?.toString(),
        businessName: json['business_name']?.toString(),
      );
}

extension _FirstChars on String {
  String characters(int n) => length <= n ? this : substring(0, n);
}

/// `/support/me` response: profile + effective permission list.
class SupportMe {
  const SupportMe({
    required this.user,
    required this.permissions,
    required this.isAdmin,
    required this.isSenior,
  });

  final StaffUser user;
  final List<String> permissions;
  final bool isAdmin;
  final bool isSenior;

  bool can(String permission) =>
      isAdmin || permissions.contains('*') || permissions.contains(permission);

  factory SupportMe.fromJson(Map<String, dynamic> json) => SupportMe(
        user: StaffUser.fromJson(Map<String, dynamic>.from(json['user'] as Map? ?? {})),
        permissions: (json['permissions'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
        isAdmin: json['is_admin'] == true,
        isSenior: json['is_senior'] == true,
      );
}

class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final StaffUser user;
}
