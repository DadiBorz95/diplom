import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../utils/index.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    await context.read<NotificationProvider>().loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Уведомления'),
        elevation: 0,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text('Очистить все'),
                onTap: () async {
                  await context
                      .read<NotificationProvider>()
                      .clearAllNotifications();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Уведомления очищены')),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        child: Consumer<NotificationProvider>(
          builder: (context, notificationProvider, _) {
            if (notificationProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (notificationProvider.notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_off_rounded,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Нет уведомлений',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              itemCount: notificationProvider.notifications.length,
              itemBuilder: (context, index) {
                final notification =
                    notificationProvider.notifications[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: notification.isRead
                        ? Colors.white
                        : const Color(0xFF0369A1).withOpacity(0.05),
                    border: Border.all(
                      color: notification.isRead
                          ? Colors.grey[200]!
                          : const Color(0xFF0369A1).withOpacity(0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: _getNotificationColor(notification.type)
                            .withOpacity(0.1),
                      ),
                      child: Icon(
                        _getNotificationIcon(notification.type),
                        color:
                            _getNotificationColor(notification.type),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notification.title,
                      style: TextStyle(
                        fontWeight: notification.isRead
                            ? FontWeight.w500
                            : FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text(
                          notification.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormatUtil.getRelativeTime(
                            notification.createdAt,
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    trailing: SizedBox(
                      width: 100,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!notification.isRead)
                            GestureDetector(
                              onTap: () {
                                context
                                    .read<NotificationProvider>()
                                    .markAsRead(notification.id!);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: const Color(0xFF0369A1)
                                      .withOpacity(0.1),
                                ),
                                child: const Icon(
                                  Icons.done_rounded,
                                  size: 18,
                                  color: Color(0xFF0369A1),
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              context
                                  .read<NotificationProvider>()
                                  .deleteNotification(notification.id!);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: Colors.red.withOpacity(0.1),
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Colors.red[400],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  IconData _getNotificationIcon(dynamic type) {
    final typeStr = type.toString().split('.').last;
    switch (typeStr) {
      case 'appointment':
        return Icons.event_rounded;
      case 'reminder':
        return Icons.notifications_active_rounded;
      case 'completed':
        return Icons.check_circle_rounded;
      case 'alert':
        return Icons.warning_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  Color _getNotificationColor(dynamic type) {
    final typeStr = type.toString().split('.').last;
    switch (typeStr) {
      case 'appointment':
        return const Color(0xFF0369A1);
      case 'reminder':
        return const Color(0xFF16A34A);
      case 'completed':
        return const Color(0xFF16A34A);
      case 'alert':
        return const Color(0xFFFB923C);
      default:
        return Colors.grey;
    }
  }
}
