import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class NotificationItem {
  final int id;
  final String type;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime createdAt;

  NotificationItem({
    required this.id, required this.type, required this.data,
    required this.isRead, required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      type: json['type'] ?? '',
      data: json['data'] is Map ? Map<String, dynamic>.from(json['data']) : {},
      isRead: json['read_at'] != null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class NotificationsView extends ConsumerStatefulWidget {
  const NotificationsView({Key? key}) : super(key: key);

  @override
  ConsumerState<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends ConsumerState<NotificationsView> {
  List<NotificationItem> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final dio = ref.read(dioProvider);
      final resp = await dio.get(ApiEndpoints.notifications);
      final d = resp.data['data'];
      final List list = d['notifications'];
      setState(() {
        _notifications = list.map((e) => NotificationItem.fromJson(e)).toList();
        _unreadCount = d['unread_count'] ?? 0;
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _isLoading = false; });
    }
  }

  Future<void> _markAllRead() async {
    try {
      final dio = ref.read(dioProvider);
      await dio.post(ApiEndpoints.readNotifications);
      setState(() {
        _unreadCount = 0;
        _notifications = _notifications.map((n) => NotificationItem(
          id: n.id, type: n.type, data: n.data, isRead: true, createdAt: n.createdAt)).toList();
      });
    } catch (_) {}
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'like': return Icons.favorite_rounded;
      case 'comment': return Icons.chat_bubble_rounded;
      case 'forum_reply': return Icons.forum_rounded;
      case 'announcement': return Icons.campaign_rounded;
      case 'chat': return Icons.message_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'like': return AppColors.error;
      case 'comment': return AppColors.primary;
      case 'forum_reply': return AppColors.secondary;
      case 'announcement': return AppColors.accent;
      case 'chat': return Colors.purple;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Text('Notifikasi'),
          if (_unreadCount > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(12)),
              child: Text('$_unreadCount', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ]),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Tandai semua dibaca', style: TextStyle(color: AppColors.primary, fontSize: 12)),
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _error != null
              ? ErrorStateWidget(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: _notifications.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 120),
                          Center(child: Column(children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Belum ada notifikasi.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ])),
                        ])
                      : ListView.separated(
                          itemCount: _notifications.length,
                          separatorBuilder: (_, __) => Divider(height: 1,
                              color: isDark ? AppColors.borderDark : AppColors.borderLight),
                          itemBuilder: (context, i) {
                            final notif = _notifications[i];
                            final message = notif.data['message'] ?? 'Notifikasi baru';
                            final timeStr = DateFormat('dd MMM, HH:mm', 'id').format(notif.createdAt.toLocal());
                            final iconColor = _colorForType(notif.type);

                            return Container(
                              color: notif.isRead
                                  ? Colors.transparent
                                  : iconColor.withOpacity(0.05),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                leading: Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
                                  child: Icon(_iconForType(notif.type), color: iconColor, size: 24),
                                ),
                                title: Text(message,
                                    style: TextStyle(
                                      fontSize: 14, height: 1.4,
                                      fontWeight: notif.isRead ? FontWeight.normal : FontWeight.w600,
                                    )),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(timeStr, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                                ),
                                trailing: !notif.isRead
                                    ? Container(width: 8, height: 8,
                                        decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle))
                                    : null,
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
