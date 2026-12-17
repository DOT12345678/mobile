import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/demo_data.dart';
import '../models/repair_shop.dart';
import '../services/location_service.dart';
import '../services/repair_service.dart';
import '../theme/app_colors.dart';
import '../utils/geo.dart';
import '../widgets/status_badge.dart';

/// Ойрхон засварын газруудын газрын зураг — OpenStreetMap (API key шаардлагагүй).
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();
  String? _selectedShopId;
  late bool _centeredOnUser = locationState.hasPosition;

  @override
  void initState() {
    super.initState();
    locationState.addListener(_onLocationChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!locationState.hasPosition &&
          locationState.status == LocationStatus.unknown) {
        locationState.request();
      }
    });
  }

  void _onLocationChanged() {
    if (!mounted) return;
    if (locationState.hasPosition && !_centeredOnUser) {
      _centeredOnUser = true;
      _mapController.move(
        LatLng(locationState.lat!, locationState.lng!),
        15,
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    locationState.removeListener(_onLocationChanged);
    _mapController.dispose();
    super.dispose();
  }

  void _recenter() {
    if (!locationState.hasPosition) {
      locationState.request();
      return;
    }
    _mapController.move(
      LatLng(locationState.lat!, locationState.lng!),
      15,
    );
  }

  void _selectShop(RepairShop shop) {
    setState(() => _selectedShopId = shop.id);
    _mapController.move(LatLng(shop.latitude, shop.longitude), 16);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Засварын газар — газрын зураг')),
      body: ListenableBuilder(
        listenable: Listenable.merge([locationState]),
        builder: (context, _) {
          final center = locationState.hasPosition
              ? LatLng(locationState.lat!, locationState.lng!)
              : const LatLng(ubLatitude, ubLongitude);
          final shops = RepairService.searchShops(
            sortByDistance: locationState.hasPosition,
            userLat: locationState.lat,
            userLng: locationState.lng,
          );
          final selected = _selectedShopId == null
              ? null
              : DemoData.shopById(_selectedShopId!);
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: locationState.hasPosition ? 14 : 12,
                  onTap: (_, _) => setState(() => _selectedShopId = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.flutter_application_1',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final near in shops)
                        Marker(
                          point: LatLng(
                            near.shop.latitude,
                            near.shop.longitude,
                          ),
                          width: 44,
                          height: 44,
                          child: GestureDetector(
                            onTap: () => _selectShop(near.shop),
                            child: Icon(
                              Icons.build_circle,
                              size: 36,
                              color: _selectedShopId == near.shop.id
                                  ? AppColors.accentOrange
                                  : AppColors.primaryBlue,
                              shadows: const [
                                Shadow(color: Colors.black38, blurRadius: 4),
                              ],
                            ),
                          ),
                        ),
                      if (locationState.hasPosition)
                        Marker(
                          point: LatLng(
                            locationState.lat!,
                            locationState.lng!,
                          ),
                          width: 28,
                          height: 28,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                BorderSide(color: Colors.white, width: 3),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              // Дээд талын байршлын төлөв.banner
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: _LocationBanner(),
              ),
              // Миний байршил руу төвлөрөх товч
              Positioned(
                top: 64,
                right: 12,
                child: FloatingActionButton.small(
                  heroTag: 'recenter',
                  backgroundColor: AppColors.white,
                  onPressed: _recenter,
                  child: const Icon(
                    Icons.my_location,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              // Доод талын ойрхон газруудын жагсаалт
              if (selected == null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _ShopStrip(
                    shops: shops,
                    selectedId: _selectedShopId,
                    onSelect: _selectShop,
                  ),
                )
              else
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: _ShopSheet(shopId: selected.id),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ShopStrip extends StatelessWidget {
  const _ShopStrip({
    required this.shops,
    required this.selectedId,
    required this.onSelect,
  });

  final List<NearbyShop> shops;
  final String? selectedId;
  final void Function(RepairShop shop) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 108,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Text(
              'Ойрхон засварын газрууд',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: shops.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final near = shops[i];
                final shop = near.shop;
                final isSelected = selectedId == shop.id;
                return GestureDetector(
                  onTap: () => onSelect(shop),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 200,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBlue.withValues(alpha: 0.08)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: shop.imageAsset != null
                                  ? Image.asset(
                                      shop.imageAsset!,
                                      width: 34,
                                      height: 34,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: 34,
                                      height: 34,
                                      color: AppColors.primaryBlue
                                          .withValues(alpha: 0.1),
                                      child: const Icon(
                                        Icons.build,
                                        size: 18,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                shop.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          shop.address,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.amber,
                            ),
                            Text(
                              shop.rating.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 11),
                            ),
                            const Spacer(),
                            if (near.distanceKm >= 0)
                              Text(
                                formatDistance(near.distanceKm),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = locationState;
    if (s.hasPosition) {
      return _card(
        icon: Icons.my_location,
        color: AppColors.success,
        text: 'Байршил идэвхтэй — газруудыг зайтай харуулж байна',
      );
    }
    return _card(
      icon: Icons.location_off_outlined,
      color: AppColors.accentOrange,
      text: s.permissionDenied
          ? 'Байршлын зөвшөөрөл татгалзсан'
          : 'Байршил байхгүй — зайг тооцохын тулд зөвшөөрөл өгнө үү',
      action: s.permissionDenied ? s.openSettings : s.request,
      actionLabel: s.permissionDenied ? 'Тохиргоо нээх' : 'Зөвшөөрөл авах',
    );
  }

  Widget _card({
    required IconData icon,
    required Color color,
    required String text,
    VoidCallback? action,
    String actionLabel = 'Зөвшөөрөл авах',
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
        if (action != null)
          TextButton(onPressed: action, child: Text(actionLabel)),
      ],
    ),
  );
}

class _ShopSheet extends StatelessWidget {
  const _ShopSheet({required this.shopId});
  final String shopId;

  @override
  Widget build(BuildContext context) {
    final shop = DemoData.shopById(shopId);
    if (shop == null) return const SizedBox.shrink();
    final dist = locationState.hasPosition
        ? formatDistance(
            haversineKm(
              locationState.lat!,
              locationState.lng!,
              shop.latitude,
              shop.longitude,
            ),
          )
        : null;
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    shop.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (dist != null)
                  StatusBadge(label: dist, color: AppColors.primaryBlue),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              shop.address,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/shop/${shop.id}'),
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: const Text('Дэлгэрэнгүй'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse(
                        'https://www.google.com/maps/dir/?api=1&destination=${shop.latitude},${shop.longitude}',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Чиглэл'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
