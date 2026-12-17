import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/demo_data.dart';
import '../models/service_item.dart';
import '../services/repair_service.dart';
import '../theme/app_colors.dart';
import '../widgets/service_card.dart';

/// Засвар үйлчилгээний жагсаалт — 10 төрөл.
/// `?focus=serviceId` query param-аар тодорхой үйлчилгээг онцлох.
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key, this.focusId});
  final String? focusId;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  @override
  Widget build(BuildContext context) {
    final services = List<ServiceItem>.from(DemoData.services);
    if (widget.focusId != null) {
      services.sort((a, b) {
        if (a.id == widget.focusId) return -1;
        if (b.id == widget.focusId) return 1;
        return 0;
      });
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Засвар үйлчилгээ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final s in services) _ServiceTile(service: s),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service});
  final ServiceItem service;

  @override
  Widget build(BuildContext context) {
    final shops = RepairService.shopsForService(service.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.accentOrange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(serviceIcon(service.iconName), color: AppColors.accentOrange),
        ),
        title: Text(
          service.name,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          service.priceLabel + (service.isPriceDemo ? ' (жишээ)' : ''),
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              service.description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const _Label('Энэ үйлчилгээг үзүүлдэг газрууд'),
          for (final shop in shops)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.storefront_outlined,
                color: AppColors.primaryBlue,
                size: 20,
              ),
              title: Text(
                shop.name,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                shop.workingHours,
                style: const TextStyle(fontSize: 11),
              ),
              trailing: const Icon(Icons.chevron_right, size: 18),
              onTap: () => context.push('/shop/${shop.id}'),
            ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push(
                '/book',
                extra: {'serviceId': service.id},
              ),
              icon: const Icon(Icons.event_available, size: 18),
              label: const Text('Цаг захиалах'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
      ),
    ),
  );
}
