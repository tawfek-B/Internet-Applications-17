import 'dart:async';

import 'package:get/get.dart';
import '../core/api_client.dart';
import '../core/app_snack.dart';
import '../core/formatter.dart';
import '../core/session.dart';
import '../models/notification_model.dart';

class NotificationsController extends GetxController {
  static const _perPage = 20;

  final items = <NotificationModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasError = false.obs;

  int _page = 1;
  int _lastPage = 1;
  int _epoch = 0; // bumps on reset, so late responses are ignored
  Timer? _timer;

  bool get hasMore => _page < _lastPage;
  int get unreadCount => items.where((n) => !n.isRead).length;

  // ---------- lifecycle ----------

  void startPolling() {
    _timer?.cancel();
    load(spinner: false, quiet: true);
    _timer = Timer.periodic(
      const Duration(seconds: 45),
      (_) => load(spinner: false, quiet: true),
    );
  }

  void reset() {
    _epoch++;
    _timer?.cancel();
    _timer = null;
    items.clear();
    _page = 1;
    _lastPage = 1;
    isLoading.value = false;
    isLoadingMore.value = false;
    hasError.value = false;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  // ---------- parsing ----------

  Map<String, dynamic> _root(Map<String, dynamic> data) {
    final inner = data['data'];
    return inner is Map<String, dynamic> ? inner : data;
  }

  List<NotificationModel> _list(Map<String, dynamic> root) =>
      ((root['notifications'] as List?) ?? [])
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();

  int _lastOf(Map<String, dynamic> root) {
    final meta = root['meta'];
    if (meta is! Map) return 1;
    final last = Fmt.toNum(meta['last_page']).toInt();
    return last < 1 ? 1 : last;
  }

  // ---------- loading ----------

  /// spinner: full-screen spinner (first load).
  /// quiet: no error snackbar (used by background polling).
  Future<void> load({bool spinner = true, bool quiet = false}) async {
    if (isLoading.value) return;
    final epoch = _epoch;
    if (spinner) isLoading.value = true;
    hasError.value = false;
    try {
      final data = await ApiClient.get(
        '/notifications?page=1&per_page=$_perPage',
        auth: true,
      );
      if (epoch != _epoch) return;

      final root = _root(data);
      final fresh = _list(root);
      _lastPage = _lastOf(root);

      if (!spinner && items.isNotEmpty) {
        // keep older pages that were already loaded
        final freshIds = fresh.map((n) => n.id).toSet();
        final older = items.where((n) => !freshIds.contains(n.id)).toList();
        items.assignAll([...fresh, ...older]);
      } else {
        items.assignAll(fresh);
        _page = 1;
      }
    } on ApiException catch (e) {
      if (epoch != _epoch) return;
      hasError.value = items.isEmpty;
      if (!quiet) AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      if (epoch != _epoch) return;
      hasError.value = items.isEmpty;
      if (!quiet) AppSnack.error('err_unexpected'.tr);
    } finally {
      if (epoch == _epoch) isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || isLoading.value || !hasMore) return;
    final epoch = _epoch;
    isLoadingMore.value = true;
    try {
      final next = _page + 1;
      final data = await ApiClient.get(
        '/notifications?page=$next&per_page=$_perPage',
        auth: true,
      );
      if (epoch != _epoch) return;

      final root = _root(data);
      final ids = items.map((n) => n.id).toSet();
      items.addAll(_list(root).where((n) => !ids.contains(n.id)));
      _page = next;
      _lastPage = _lastOf(root);
    } on ApiException catch (e) {
      AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      AppSnack.error('err_unexpected'.tr);
    } finally {
      if (epoch == _epoch) isLoadingMore.value = false;
    }
  }

  // ---------- mark as read ----------

  void _setRead(int id, bool read) {
    final i = items.indexWhere((n) => n.id == id);
    if (i != -1) items[i] = items[i].copyWith(isRead: read);
  }

  Future<void> markAsRead(NotificationModel n) async {
    if (n.isRead) return;
    _setRead(n.id, true); // instant feedback
    try {
      await ApiClient.patch('/notifications/${n.id}/read', auth: true);
    } on ApiException catch (e) {
      _setRead(n.id, false);
      AppSnack.error(e.message);
      if (e.statusCode == 401) Session.end();
    } catch (_) {
      _setRead(n.id, false);
      AppSnack.error('err_unexpected'.tr);
    }
  }
}
