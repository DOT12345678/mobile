import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/booking.dart';
import '../state/bookings.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/status_badge.dart';

/// Миний захиалгууд — local store-оос уншина.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  BookingStatus? _filter;

  @override
  void initState() {
    super.initState();
    bookingStore.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Миний захиалгууд')),
      body: ListenableBuilder(
        listenable: bookingStore,
        builder: (context, _) {
          final all = bookingStore.bookings;
          final bookings = _filter == null
              ? all
              : all.where((b) => b.status == _filter).toList();
          return Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: [
                    for (final (label, st) in [
                      ('Бүгд', null),
                      ('Хүлээгдэж', BookingStatus.pending),
                      ('Баталгаажсан', BookingStatus.confirmed),
                      ('Дууссан', BookingStatus.completed),
                      ('Цуцлагдсан', BookingStatus.cancelled),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == st,
                          onSelected: (_) => setState(() => _filter = st),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: bookings.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'Захиалга алга',
                        subtitle: 'Засварын газраас цаг захиалах товчийг дарна уу',
                        actionLabel: 'Засварын газрууд',
                        onAction: () => context.go('/repair'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: bookings.length,
                        itemBuilder: (context, i) =>
                            _BookingTile(booking: bookings[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.shopName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              BookingStatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 8),
          _line(Icons.directions_car_outlined, booking.vehicleLabel),
          _line(Icons.build_outlined, booking.serviceName),
          _line(
            Icons.event_outlined,
            '${booking.dateLabel} · ${booking.timeLabel}',
          ),
          _line(Icons.confirmation_number_outlined, booking.id),
          if (booking.photoPath != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(booking.photoPath!),
                  height: 90,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    ),
  );
}
