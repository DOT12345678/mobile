import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/demo_data.dart';
import '../state/auth_service.dart';
import '../state/saved_shops.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/repair_card.dart';

/// Профайл: мэдээлэл, автомашинууд, хадгалсан газрууд, тохиргоо.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл')),
      body: ListenableBuilder(
        listenable: Listenable.merge([auth, savedShopIds]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.12),
                      child: const Icon(
                        Icons.person,
                        size: 30,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.displayName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            auth.email ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader(title: 'Миний автомашинууд'),
            Card(
              child: auth.vehicles.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            'Автомашин нэмээгүй байна',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => _addVehicleSheet(context),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Автомашин нэмэх'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        for (final v in auth.vehicles)
                          ListTile(
                            leading: const Icon(Icons.directions_car_outlined),
                            title: Text(v.label),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => auth.removeVehicle(v.id),
                            ),
                          ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.add),
                          title: const Text('Автомашин нэмэх'),
                          onTap: () => _addVehicleSheet(context),
                        ),
                      ],
                    ),
            ),
            SectionHeader(
              title: 'Хадгалсан засварын газрууд (${savedShopIds.value.length})',
              trailing: savedShopIds.value.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => context.push('/saved'),
                      child: const Text('Бүгд'),
                    ),
            ),
            if (savedShopIds.value.isNotEmpty)
              ...DemoData.shops
                  .where((s) => savedShopIds.value.contains(s.id))
                  .take(3)
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RepairCard(shop: s),
                    ),
                  ),
            const SectionHeader(title: 'Бусад'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: const Text('Миний захиалгууд'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/orders'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined),
                    title: const Text('Тохиргоо'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/settings'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.lock_reset),
                    title: const Text('Нууц үг солих'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/change-password'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Байршил'),
                    subtitle: const Text('Зөвшөөрлийг системийн тохиргооноос удирдана'),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(
                      Icons.logout,
                      color: AppColors.danger,
                    ),
                    title: const Text(
                      'Системээс гарах',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    onTap: () {
                      auth.logout();
                      context.go('/login');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addVehicleSheet(BuildContext context) {
    final remaining = DemoData.vehicles
        .where((v) => !auth.vehicles.any((x) => x.id == v.id))
        .toList();
    if (remaining.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Бүх загвар нэмэгдсэн байна')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Автомашин сонгох',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            for (final v in remaining)
              ListTile(
                leading: const Icon(Icons.directions_car_outlined),
                title: Text(v.label),
                onTap: () {
                  auth.addVehicle(v.id);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}
