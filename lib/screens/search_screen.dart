import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/demo_data.dart';
import '../services/location_service.dart';
import '../services/repair_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/repair_card.dart';
import '../widgets/service_card.dart';
import '../widgets/spare_part_card.dart';

/// Нэгдсэн хайлт: засварын газар / сэлбэг / үйлчилгээ.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _ctrl;
  String _query = '';
  String _vehicleId = 'Бүгд';
  String _category = 'Бүгд';
  String _scope = 'Бүгд'; // Бүгд | Засварын газар | Сэлбэг | Үйлчилгээ

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<Widget> _results() {
    final q = _query.trim().toLowerCase();
    switch (_scope) {
      case 'Засварын газар':
        final shops = RepairService.searchShops(
          query: _query,
          sortByDistance: locationState.hasPosition,
          userLat: locationState.lat,
          userLng: locationState.lng,
        );
        return [
          for (final s in shops)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RepairCard(
                shop: s.shop,
                distanceKm: s.distanceKm < 0 ? null : s.distanceKm,
              ),
            ),
        ];
      case 'Сэлбэг':
        final parts = SparePartService.search(
          query: _query,
          vehicleId: _vehicleId == 'Бүгд' ? null : _vehicleId,
          category: _category,
        );
        return [
          if (parts.isEmpty)
            const EmptyState(
              icon: Icons.search_off,
              title: 'Сэлбэг олдсонгүй',
              subtitle: 'Өөр загвар эсвэл kategori сонгоно уу',
            ),
          for (final p in parts)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SparePartCard(part: p, shop: DemoData.partShop(p)),
            ),
        ];
      case 'Үйлчилгээ':
        final services = DemoData.services
            .where(
              (s) =>
                  q.isEmpty ||
                  s.name.toLowerCase().contains(q) ||
                  s.description.toLowerCase().contains(q),
            )
            .toList();
        return [
          if (services.isEmpty)
            const EmptyState(
              icon: Icons.search_off,
              title: 'Үйлчилгээ олдсонгүй',
            ),
          for (final s in services)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ServiceCard(
                service: s,
                onTap: () => context.push('/services?focus=${s.id}'),
              ),
            ),
        ];
      default:
        // Бүгд — компонент хэсгүүдийг зэрэгцүүлнэ
        final shops = RepairService.searchShops(
          query: _query,
          sortByDistance: locationState.hasPosition,
          userLat: locationState.lat,
          userLng: locationState.lng,
        ).take(3).toList();
        final parts = SparePartService.search(query: _query).take(4).toList();
        final services = DemoData.services
            .where(
              (s) =>
                  q.isEmpty ||
                  s.name.toLowerCase().contains(q) ||
                  s.description.toLowerCase().contains(q),
            )
            .take(4)
            .toList();
        return [
          if (shops.isNotEmpty) ...[
            const _ResultLabel('Засварын газрууд'),
            for (final s in shops)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RepairCard(
                  shop: s.shop,
                  distanceKm: s.distanceKm < 0 ? null : s.distanceKm,
                ),
              ),
          ],
          if (parts.isNotEmpty) ...[
            const _ResultLabel('Сэлбэгүүд'),
            for (final p in parts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SparePartCard(part: p, shop: DemoData.partShop(p)),
              ),
          ],
          if (services.isNotEmpty) ...[
            const _ResultLabel('Үйлчилгээ'),
            for (final s in services)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ServiceCard(
                  service: s,
                  onTap: () => context.push('/services?focus=${s.id}'),
                ),
              ),
          ],
          if (shops.isEmpty && parts.isEmpty && services.isEmpty)
            const EmptyState(
              icon: Icons.search_off,
              title: 'Илэрц олдсонгүй',
              subtitle: 'Өөр түлхүүр үг эсвэл шүүлтүүр ашиглана уу',
            ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Хайлт')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: CustomSearchBar(
              controller: _ctrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final scope in ['Бүгд', 'Засварын газар', 'Сэлбэг', 'Үйлчилгээ'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(scope),
                      selected: _scope == scope,
                      onSelected: (_) => setState(() => _scope = scope),
                    ),
                  ),
              ],
            ),
          ),
          if (_scope == 'Сэлбэг')
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
          if (_scope == 'Сэлбэг')
            SizedBox(
              height: 40,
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
          Expanded(
            child: ListenableBuilder(
              listenable: locationState,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(16),
                children: _results(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultLabel extends StatelessWidget {
  const _ResultLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 10),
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
