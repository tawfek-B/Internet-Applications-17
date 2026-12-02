import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/notifications_controller.dart';
import '../core/app_colors.dart';
import '../core/time_ago.dart';
import '../models/notification_model.dart';
import '../widgets/state_view.dart';
import 'order_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationsController c = Get.find<NotificationsController>();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    // spinner only if there's nothing to show yet
    c.load(spinner: c.items.isEmpty);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) c.loadMore();
  }

  void _open(NotificationModel n) {
    c.markAsRead(n);
    final orderId = n.orderId;
    if (orderId != null) {
      Get.to(() => OrderDetailsScreen(orderId: orderId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('notifications'.tr)),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          );
        }
        if (c.hasError.value) {
          return StateView(
            icon: Icons.wifi_off_rounded,
            text: 'err_generic'.tr,
            buttonLabel: 'retry'.tr,
            onPressed: c.load,
          );
        }

        final list = c.items.toList();
        final unread = c.unreadCount;
        final loadingMore = c.isLoadingMore.value;

        if (list.isEmpty) {
          return StateView(
            icon: Icons.notifications_off_outlined,
            text: 'no_notifications'.tr,
            buttonLabel: 'retry'.tr,
            onPressed: c.load,
          );
        }

        return Column(
          children: [
            if (unread > 0) _UnreadStrip(count: unread),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.blue,
                onRefresh: () => c.load(spinner: false),
                child: ListView.separated(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: list.length + (loadingMore ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    if (i == list.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.blue,
                            ),
                          ),
                        ),
                      );
                    }
                    final n = list[i];
                    return _NotificationTile(n: n, onTap: () => _open(n));
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _UnreadStrip extends StatelessWidget {
  final int count;
  const _UnreadStrip({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.mark_email_unread_outlined,
            size: 18,
            color: AppColors.blue,
          ),
          const SizedBox(width: 8),
          Text(
            'unread_count'.trParams({'count': '$count'}),
            style: const TextStyle(
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel n;
  final VoidCallback onTap;
  const _NotificationTile({required this.n, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final unread = !n.isRead;

    final title =
        n.title.isNotEmpty
            ? n.title
            : (n.body.isNotEmpty ? n.body : 'notification'.tr);
    final showBody = n.title.isNotEmpty && n.body.isNotEmpty;

    return Material(
      color:
          unread
              ? AppColors.blue.withValues(alpha: 0.08)
              : AppColors.card(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color:
              unread
                  ? AppColors.blue.withValues(alpha: 0.35)
                  : onSurface.withValues(alpha: 0.07),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blue.withValues(alpha: unread ? 0.2 : 0.1),
                ),
                child: Icon(
                  n.orderId != null
                      ? Icons.receipt_long_outlined
                      : Icons.notifications_none_rounded,
                  color: AppColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  unread ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsetsDirectional.only(start: 8),
                            decoration: const BoxDecoration(
                              color: AppColors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    if (showBody) ...[
                      const SizedBox(height: 4),
                      Text(
                        n.body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          color: onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      timeAgo(n.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
