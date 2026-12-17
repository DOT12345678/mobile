import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/spare_part.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color, this.bg});

  final String label;
  final Color color;
  final Color? bg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg ?? color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class PartStatusBadge extends StatelessWidget {
  const PartStatusBadge({super.key, required this.status, this.stock});

  final PartStatus status;
  final int? stock;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (status) {
      PartStatus.available => (
        'БАЙГАА${stock != null ? ' · $stockш' : ''}',
        AppColors.success,
        AppColors.availableBg,
      ),
      PartStatus.lowStock => (
        'ЦӨӨН ҮЛДЭГДЭЛТЭЙ${stock != null ? ' · $stockш' : ''}',
        AppColors.warning,
        AppColors.lowStockBg,
      ),
      PartStatus.outOfStock => ('БАЙХГҮЙ', AppColors.danger, AppColors.outOfStockBg),
      PartStatus.onOrder => ('ЗАХИАЛГААР ИРНЭ', AppColors.info, AppColors.onOrderBg),
    };
    return StatusBadge(label: label, color: color, bg: bg);
  }
}

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      BookingStatus.pending => (status.label, AppColors.warning),
      BookingStatus.confirmed => (status.label, AppColors.success),
      BookingStatus.completed => ('Дууссан', AppColors.info),
      BookingStatus.cancelled => (status.label, AppColors.danger),
    };
    return StatusBadge(label: label, color: color);
  }
}
