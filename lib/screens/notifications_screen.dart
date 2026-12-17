import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/common.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    this.isRead = false,
  });
  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final bool isRead;
}

/// Демо мэдэгдлүүд — бодит push/API холбогдох хүртэл статик.
final demoNotifications = <AppNotification>[
  AppNotification(
    id: 'n1',
    title: 'Захиалга баталгаажлаа',
    body: 'BK-1042 — Toyota Service UB-д 2026-12-12 10:30-д тос, шингэн солих.',
    time: '2 цагийн өмнө',
    icon: Icons.event_available,
  ),
  AppNotification(
    id: 'n2',
    title: 'Сэлбэгийн үлдэгдэл өөрчлөгдлөө',
    body: 'Тосны шүүлтүүр (Prius) — Баянзүрх Авто Засвар: 24ш.',
    time: 'Өчигдөр',
    icon: Icons.inventory_2_outlined,
  ),
  AppNotification(
    id: 'n3',
    title: 'Шинэ үйлчилгээ',
    body: 'Toyota Service UB зимийн хөнгөлөлт — хямд үйлчилгээ.',
    time: '3 хоногийн өмнө',
    icon: Icons.card_giftcard,
    isRead: true,
  ),
];

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Мэдэгдэл')),
    body: demoNotifications.isEmpty
        ? const EmptyState(
            icon: Icons.notifications_none,
            title: 'Мэдэгдэл алга',
          )
        : ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: demoNotifications.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final n = demoNotifications[i];
              return Card(
                color: n.isRead ? null : AppColors.primaryBlue.withValues(alpha: 0.05),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.12),
                    child: Icon(n.icon, color: AppColors.primaryBlue, size: 20),
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w800,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(n.body, style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        n.time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
  );
}
