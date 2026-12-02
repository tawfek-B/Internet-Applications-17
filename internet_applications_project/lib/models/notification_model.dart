import '../core/formatter.dart';

class NotificationModel {
  final int id;
  final String title;
  final String body;
  final String? type;
  final bool isRead;
  final DateTime? createdAt;
  final int? orderId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    required this.orderId,
  });

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
    id: id,
    title: title,
    body: body,
    type: type,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt,
    orderId: orderId,
  );

  static bool _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v == '1' || v.toLowerCase() == 'true';
    return false;
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final extra = json['data'];
    final rawOrder =
        json['order_id'] ?? (extra is Map ? extra['order_id'] : null);

    return NotificationModel(
      id: Fmt.toNum(json['id']).toInt(),
      title: (json['title'] ?? '').toString(),
      body:
          (json['body'] ?? json['message'] ?? json['content'] ?? '').toString(),
      type: json['type']?.toString(),
      isRead: _toBool(json['is_read']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      orderId: rawOrder == null ? null : int.tryParse(rawOrder.toString()),
    );
  }
}
