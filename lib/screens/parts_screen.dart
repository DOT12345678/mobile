import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/spare_part.dart';
import '../services/repair_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/spare_part_card.dart';

/// Сэлбэгийн жагсаалт — загвар, категори, төлвөөр шүүнэ.
/// Бүх өгөгдөл ДЕМО.
class PartsScreen extends StatefulWidget {
  const PartsScreen({super.key});

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _vehicleId = 'Бүгд';
  String _category = 'Бүгд';
  PartStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = SparePartService.search(
      query: _query,
      vehicleId: _vehicleId == 'Бүгд' ? null : _vehicleId,
      category: _category,
      status: _status,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Сэлбэг хайх')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: CustomSearchBar(
              controller: _search,
              hint: 'Сэлбэгийн нэрээр хайх...',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Бүх загвар'),
                    selected: _vehicleId == 'Бүгд',
                    onSelected: (_) => setState(() => _vehicleId = 'Бүгд'),
                  ),
                ),
                for (final v in DemoData.vehicles)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(v.label),
                      selected: _vehicleId == v.id,
                      onSelected: (_) => setState(() => _vehicleId = v.id),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final (label, st) in [
                  ('Бүгд', null),
                  ('Байгаа', PartStatus.available),
                  ('Цөөн', PartStatus.lowStock),
                  ('Байхгүй', PartStatus.outOfStock),
                  ('Захиалгаар', PartStatus.onOrder),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _status == st,
                      onSelected: (_) => setState(() => _status = st),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Бүх категори'),
                    selected: _category == 'Бүгд',
                    onSelected: (_) => setState(() => _category = 'Бүгд'),
                  ),
                ),
                for (final c in SparePartService.categories())
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Text(
                  '${parts.length} сэлбэг',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: parts.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Сэлбэг олдсонгүй',
                    subtitle: 'Шүүлтүүрийг өөрчилж дахин хайна уу',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: parts.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SparePartCard(
                        part: parts[i],
                        shop: DemoData.partShop(parts[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
