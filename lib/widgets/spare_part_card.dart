import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/repair_shop.dart';
import '../models/spare_part.dart';
import '../theme/app_colors.dart';
import 'status_badge.dart';

class SparePartCard extends StatelessWidget {
  const SparePartCard({super.key, required this.part, this.shop});

  final SparePart part;
  final RepairShop? shop;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/part/${part.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: part.imageAsset != null
                    ? Image.asset(
                        part.imageAsset!,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _iconBox(),
                      )
                    : _iconBox(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      part.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${part.category} · ${shop?.name ?? 'Дэлгүүр'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${part.price}₮',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        PartStatusBadge(status: part.status, stock: part.stock),
                      ],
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

  Widget _iconBox() => Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      color: _statusColor(part.status).withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(
      _iconFor(part.category),
      color: _statusColor(part.status),
      size: 28,
    ),
  );

  static Color _statusColor(PartStatus s) => switch (s) {
    PartStatus.available => AppColors.success,
    PartStatus.lowStock => AppColors.warning,
    PartStatus.outOfStock => AppColors.danger,
    PartStatus.onOrder => AppColors.info,
  };

  static IconData _iconFor(String category) => switch (category) {
    'Тосны систем' => Icons.opacity,
    'Агаарын систем' => Icons.air,
    'Тормосны систем' => Icons.disc_full,
    'Цахилгаан' => Icons.bolt,
    'Хөдөлгүүр' => Icons.settings,
    'Дугуй' => Icons.circle_outlined,
    'Кузов' => Icons.directions_car,
    'Явах эд анги' => Icons.build,
    _ => Icons.settings_outlined,
  };
}
