import 'package:flutter/material.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final bool isRead;
  final IconData icon;
  final Color iconColor;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
    required this.icon,
    required this.iconColor,
  });
}

final List<NotificationItem> _notifications = [
  NotificationItem(
    id: '1',
    title: 'Expense Added',
    message: 'Khalid added Dinner expense of Rs. 500 in Hostel Room 4',
    time: '5 min ago',
    icon: Icons.restaurant_outlined,
    iconColor: Colors.orange,
  ),
  NotificationItem(
    id: '2',
    title: 'Payment Received',
    message: 'You received Rs. 2,000 from Abdul Rehman',
    time: '1 hour ago',
    icon: Icons.payments_outlined,
    iconColor: Colors.green,
  ),
  NotificationItem(
    id: '3',
    title: 'New Member Added',
    message: 'Asif Ahmed joined Hostel Room 4',
    time: 'Yesterday',
    icon: Icons.person_add_outlined,
    iconColor: const Color(0xFF005BEA),
  ),
  NotificationItem(
    id: '4',
    title: 'Settlement Completed',
    message: 'You settled Rs. 500 with Ayyan',
    time: 'Yesterday',
    icon: Icons.handshake_outlined,
    iconColor: Colors.teal,
  ),
  NotificationItem(
    id: '5',
    title: 'Expense Added',
    message: 'Rehan added Lunch expense of Rs. 350 in Office Lunch',
    time: 'Apr 28',
    icon: Icons.restaurant_outlined,
    iconColor: Colors.orange,
  ),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> _notifs = _notifications;

  int get _unreadCount => _notifs.where((n) => !n.isRead).length;

  void _markAllAsRead() {
    setState(() {
      for (var i = 0; i < _notifs.length; i++) {
        _notifs[i] = NotificationItem(
          id: _notifs[i].id,
          title: _notifs[i].title,
          message: _notifs[i].message,
          time: _notifs[i].time,
          isRead: true,
          icon: _notifs[i].icon,
          iconColor: _notifs[i].iconColor,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Mark all read',
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF005BEA),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: _notifs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_outlined,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _notifs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notif = _notifs[index];
                return _NotificationTile(notification: notif);
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationItem notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: notification.isRead ? Colors.grey.shade200 : const Color(0xFF005BEA).withValues(alpha: 0.2),
          width: notification.isRead ? 1 : 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: notification.iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              notification.icon,
              color: notification.iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
                          color: notification.isRead ? Colors.grey.shade700 : Colors.black87,
                        ),
                      ),
                    ),
                    Text(
                      notification.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: TextStyle(
                    fontSize: 13,
                    color: notification.isRead ? Colors.grey.shade500 : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          if (!notification.isRead)
            Container(
              height: 10,
              width: 10,
              decoration: const BoxDecoration(
                color: Color(0xFF005BEA),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}