import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/demo_data.dart';
import '../models/spare_part.dart';
import '../services/repair_service.dart';
import '../services/location_service.dart';
import '../state/saved_shops.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/repair_card.dart';
import '../widgets/service_card.dart';
import '../widgets/status_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Нүүр хуудас нээгдэхэд л байршил хүснэ.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!locationState.hasPosition &&
          locationState.status == LocationStatus.unknown) {
        locationState.request();
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Засвар & Сэлбэг'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: locationState,
        builder: (context, _) {
          final nearShops = RepairService.searchShops(
            sortByDistance: locationState.hasPosition,
            userLat: locationState.lat,
            userLng: locationState.lng,
          );
          final popularParts = DemoData.parts
              .where(
                (p) =>
                    p.status == PartStatus.available ||
                    p.status == PartStatus.lowStock,
              )
              .take(6)
              .toList();
          return RefreshIndicator(
            onRefresh: () => locationState.request(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _LocationBanner(),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => context.push('/search'),
                  child: AbsorbPointer(
                    child: CustomSearchBar(
                      controller: _search,
                      hint: 'Засвар, сэлбэг хайх...',
                    ),
                  ),
                ),
                SectionHeader(
                  title: 'Танд ойрхон засварын газрууд',
                  trailing: TextButton(
                    onPressed: () => context.push('/map'),
                    child: const Text('Бүгд'),
                  ),
                ),
                if (nearShops.isEmpty)
                  const EmptyState(
                    icon: Icons.build_circle_outlined,
                    title: 'Засварын газар олдсонгүй',
                  )
                else
                  for (final near in nearShops.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RepairCard(
                        shop: near.shop,
                        distanceKm: near.distanceKm < 0 ? null : near.distanceKm,
                      ),
                    ),
                SectionHeader(
                  title: 'Түгээмэл сэлбэгүүд',
                  trailing: TextButton(
                    onPressed: () => context.go('/parts'),
                    child: const Text('Бүгд'),
                  ),
                ),
                SizedBox(
                  height: 132,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: popularParts.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final p = popularParts[i];
                      return SizedBox(
                        width: 220,
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.push('/part/${p.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${p.price}₮',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  PartStatusBadge(
                                    status: p.status,
                                    stock: p.stock,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SectionHeader(title: 'Засвар үйлчилгээний төрлүүд'),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.4,
                  children: [
                    for (final s in DemoData.services.take(6))
                      ServiceCard(
                        service: s,
                        onTap: () => context.push('/services?focus=${s.id}'),
                      ),
                  ],
                ),
                const SectionHeader(title: 'Онцлох засварын газрууд'),
                ...DemoData.shops
                    .where((s) => s.rating >= 4.5)
                    .take(2)
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: RepairCard(shop: s),
                      ),
                    ),
                SectionHeader(
                  title: 'Сүүлд үзсэн засварын газрууд',
                  trailing: ListenableBuilder(
                    listenable: savedShopIds,
                    builder: (context, _) => savedShopIds.value.isEmpty
                        ? const SizedBox.shrink()
                        : TextButton(
                            onPressed: () => context.push('/saved'),
                            child: const Text('Хадгалсан'),
                          ),
                  ),
                ),
                ListenableBuilder(
                  listenable: savedShopIds,
                  builder: (context, _) {
                    if (savedShopIds.value.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'Хадгалсан засварын газар алга. Дэлгэрэнгүй хэсгээс од họголж хадгална уу.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      );
                    }
                    final saved = DemoData.shops
                        .where((s) => savedShopIds.value.contains(s.id))
                        .toList();
                    return Column(
                      children: [
                        for (final s in saved)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RepairCard(shop: s),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LocationBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locationState,
      builder: (context, _) {
        final s = locationState;
        if (s.hasPosition) {
          return _banner(
            icon: Icons.my_location,
            color: AppColors.success,
            text: 'Байршил идэвхтэй — зайг бодитоор тооцож байна',
          );
        }
        return _banner(
          icon: Icons.location_off_outlined,
          color: AppColors.accentOrange,
          text: s.permissionDenied
              ? 'Байршлын зөвшөөрөл татгалзсан'
              : 'Байршил байхгүй — ойрхон газрыг харахын тулд зөвшөөрөл өгнө үү',
          action: s.permissionDenied
              ? TextButton(
                  onPressed: locationState.openSettings,
                  child: const Text('Тохиргоо нээх'),
                )
              : TextButton(
                  onPressed: locationState.request,
                  child: const Text('Зөвшөөрөл авах'),
                ),
        );
      },
    );
  }

  Widget _banner({
    required IconData icon,
    required Color color,
    required String text,
    Widget? action,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
        ),
        ?action,
      ],
    ),
  );
}
