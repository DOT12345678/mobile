import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/location_service.dart';
import '../state/app_settings.dart';
import '../state/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/status_badge.dart';

/// Тохиргоо: харагдах байдал, байршил, app мэдээлэл.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Тохиргоо')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('Харагдах байдал'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: ListenableBuilder(
              listenable: appSettings,
              builder: (context, _) => SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Гэрэл'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Харанхуй'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {appSettings.mode == ThemeMode.system ? ThemeMode.light : appSettings.mode},
                onSelectionChanged: (s) => appSettings.setMode(s.first),
              ),
            ),
          ),
        ),
        const _SectionTitle('Байршил'),
        Card(
          child: ListenableBuilder(
            listenable: locationState,
            builder: (context, _) {
              final s = locationState;
              return Column(
                children: [
                  ListTile(
                    leading: Icon(
                      s.hasPosition
                          ? Icons.my_location
                          : Icons.location_off_outlined,
                      color: s.hasPosition
                          ? AppColors.success
                          : AppColors.accentOrange,
                    ),
                    title: const Text('Байршлын зөвшөөрөл'),
                    subtitle: Text(
                      s.hasPosition
                          ? 'Идэвхтэй — зайг бодитоор тооцож байна'
                          : s.permissionDenied
                          ? 'Татгалзсан — системийн тохиргооноос нээнэ үү'
                          : 'Идэвхгүй',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: s.hasPosition
                        ? const StatusBadge(
                            label: 'ИДЭВХТЭЙ',
                            color: AppColors.success,
                          )
                        : TextButton(
                            onPressed: locationState.request,
                            child: const Text('Зөвшөөрөл авах'),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
        const _SectionTitle('Аппликейшн'),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Засвар & Сэлбэг'),
                subtitle: Text('v1.0.0 — Бүх өгөгдөл демо'),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.danger),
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
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
      ),
    ),
  );
}
