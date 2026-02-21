import 'package:flutter/material.dart';
import '../models/index.dart';

class NotificationItem extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const NotificationItem({
    Key? key,
    required this.notification,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: notification.isRead ? Colors.grey : Colors.blue,
        child: Icon(
          _getNotificationIcon(),
          color: Colors.white,
        ),
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      subtitle: Text(notification.message),
      trailing: SizedBox(
        width: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
      onTap: onTap,
    );
  }

  IconData _getNotificationIcon() {
    switch (notification.type.toString().split('.').last) {
      case 'appointment':
        return Icons.event;
      case 'reminder':
        return Icons.notifications;
      case 'completed':
        return Icons.check_circle;
      case 'alert':
        return Icons.warning;
      default:
        return Icons.info;
    }
  }
}
