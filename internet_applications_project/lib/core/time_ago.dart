import 'package:get/get.dart';

String timeAgo(DateTime? t) {
  if (t == null) return '';
  final diff = DateTime.now().toUtc().difference(t.toUtc());
  if (diff.inMinutes < 1) return 'time_now'.tr;
  if (diff.inMinutes < 60) {
    return 'time_min'.trParams({'n': '${diff.inMinutes}'});
  }
  if (diff.inHours < 24) {
    return 'time_hour'.trParams({'n': '${diff.inHours}'});
  }
  if (diff.inDays < 7) return 'time_day'.trParams({'n': '${diff.inDays}'});

  final l = t.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)}';
}
