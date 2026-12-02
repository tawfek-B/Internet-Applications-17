class UserModel {
  final int? id;
  final String name;
  final String email;
  final bool isAdmin;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.isAdmin,
  });

  static bool _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v == '1' || v.toLowerCase() == 'true';
    return false;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: (json['id'] as num?)?.toInt(),
    name: json['name']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    isAdmin: _toBool(json['is_admin']),
  );
}
