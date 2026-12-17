import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/demo_data.dart';
import '../models/spare_part.dart';
import '../models/vehicle.dart';
import '../services/repair_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/service_card.dart';
import '../widgets/status_badge.dart';

class PartDetailScreen extends StatefulWidget {
  const PartDetailScreen({super.key, required this.partId});
  final String partId;

  @override
  State<PartDetailScreen> createState() => _PartDetailScreenState();
}

class _PartDetailScreenState extends State<PartDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final matches = DemoData.parts.where((p) => p.id == widget.partId);
    final part = matches.isEmpty ? null : matches.first;
    if (part == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Сэлбэг олдсонгүй',
        ),
      );
    }
    final shop = DemoData.partShop(part);
    final vehicles = part.vehicleIds
        .map(DemoData.vehicleById)
        .whereType<Vehicle>()
        .toList();
    final alternatives = SparePartService.alternativesFor(part);

    return Scaffold(
      appBar: AppBar(title: Text(part.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: part.imageAsset != null
                  ? Image.asset(
                      part.imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _partHeaderFallback(part),
                    )
                  : _partHeaderFallback(part),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _colorOf(part.status).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          serviceIcon(_iconFor(part.category)),
                          color: _colorOf(part.status),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              part.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              part.category,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        '${part.price}₮',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      PartStatusBadge(status: part.status, stock: part.stock),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        part.status == PartStatus.outOfStock
                            ? 'Үлдэгдэл: 0'
                            : 'Үлдэгдэл: ${part.stock}ш',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (part.description != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      part.description!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (vehicles.isNotEmpty) ...[
            const _Label('Тохирох автомашинууд'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in vehicles)
                  Chip(label: Text(v.label), visualDensity: VisualDensity.compact),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (shop != null) ...[
            const _Label('Байгаа газар'),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.storefront,
                  color: AppColors.primaryBlue,
                ),
                title: Text(
                  shop.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  shop.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/shop/${shop.id}'),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (alternatives.isNotEmpty) ...[
            const _Label('Ойрхон тохирох сэлбэгүүд'),
            for (final alt in alternatives)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AltPartTile(part: alt),
              ),
          ],
          if (part.status == PartStatus.outOfStock ||
              part.status == PartStatus.onOrder) ...[
            const SizedBox(height: 8),
            Card(
              color: AppColors.onOrderBg,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        part.status == PartStatus.onOrder
                            ? 'Энэ сэлбэг захиалгын журмаар ирнэ. Газартай холбогдож баталгаажуулна уу.'
                            : 'Энэ сэлбэг одоогоор байхгүй. Доорх нийлүүлэгчдээс хайна уу.',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: shop != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse('tel:${shop.phone.replaceAll(' ', '')}'),
                        ),
                        icon: const Icon(Icons.call, size: 18),
                        label: const Text('Утасдах'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push(
                          '/book',
                          extra: {
                            'shopId': shop.id,
                            'partId': part.id,
                          },
                        ),
                        icon: const Icon(Icons.event_available, size: 18),
                        label: const Text('Захиалах'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  static Color _colorOf(PartStatus s) => switch (s) {
    PartStatus.available => AppColors.success,
    PartStatus.lowStock => AppColors.warning,
    PartStatus.outOfStock => AppColors.danger,
    PartStatus.onOrder => AppColors.info,
  };

  static String _iconFor(String category) => switch (category) {
    'Тосны систем' => 'oil',
    'Агаарын систем' => 'air',
    'Тормосны систем' => 'disc',
    'Цахилгаан' => 'bolt',
    'Хөдөлгүүр' => 'engine',
    'Дугуй' => 'tire',
    'Кузов' => 'car',
    'Явах эд анги' => 'cogs',
    _ => 'gear',
  };
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
      ),
    ),
  );
}

class _AltPartTile extends StatelessWidget {
  const _AltPartTile({required this.part});
  final SparePart part;

  @override
  Widget build(BuildContext context) {
    final shop = DemoData.partShop(part);
    return Card(
      child: ListTile(
        leading: Icon(Icons.inventory_2_outlined, color: AppColors.primaryBlue),
        title: Text(part.name, style: const TextStyle(fontSize: 14)),
        subtitle: Text(
          '${part.category} · ${shop?.name ?? ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${part.price}₮',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            PartStatusBadge(status: part.status, stock: part.stock),
          ],
        ),
        onTap: () => context.push('/part/${part.id}'),
      ),
    );
  }
}

Widget _partHeaderFallback(SparePart part) => Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        _PartDetailScreenState._colorOf(part.status),
        _PartDetailScreenState._colorOf(part.status).withValues(alpha: 0.7),
      ],
    ),
  ),
  child: Center(
    child: Icon(
      serviceIcon(_PartDetailScreenState._iconFor(part.category)),
      size: 72,
      color: Colors.white.withValues(alpha: 0.9),
    ),
  ),
);
