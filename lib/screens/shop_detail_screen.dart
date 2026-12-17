import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/demo_data.dart';
import '../models/service_item.dart';
import '../services/location_service.dart';
import '../state/reviews.dart';
import '../state/saved_shops.dart';
import '../theme/app_colors.dart';
import '../utils/geo.dart';
import '../widgets/common.dart';
import '../widgets/service_card.dart';
import '../widgets/spare_part_card.dart';
import '../widgets/star_rating.dart';

class ShopDetailScreen extends StatefulWidget {
  const ShopDetailScreen({super.key, required this.shopId});
  final String shopId;

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final shop = DemoData.shopById(widget.shopId);
    if (shop == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.storefront_outlined,
          title: 'Засварын газар олдсонгүй',
        ),
      );
    }
    final shopServices = shop.serviceIds
        .map(DemoData.serviceById)
        .whereType<ServiceItem>()
        .toList();
    final shopParts = DemoData.parts
        .where((p) => p.shopId == shop.id)
        .toList();
    final distanceKm = locationState.hasPosition
        ? haversineKm(
            locationState.lat!,
            locationState.lng!,
            shop.latitude,
            shop.longitude,
          )
        : null;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: shop.imageAsset != null
                  ? Image.asset(
                      shop.imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _headerFallback(),
                    )
                  : _headerFallback(),
            ),
            actions: [
              ListenableBuilder(
                listenable: savedShopIds,
                builder: (context, _) {
                  final saved = savedShopIds.value.contains(shop.id);
                  return IconButton(
                    icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: () => toggleSavedShop(shop.id),
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StarRating(rating: shop.rating, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '${shop.rating.toStringAsFixed(1)} (${shop.ratingCount} сэтгэгдэл)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (distanceKm != null) ...[
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.near_me,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formatDistance(distanceKm),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(icon: Icons.location_on_outlined, text: shop.address),
                  _InfoRow(
                    icon: Icons.schedule,
                    text: 'Ажиллах цаг: ${shop.workingHours}',
                  ),
                  _InfoRow(icon: Icons.phone_outlined, text: shop.phone),
                  const SizedBox(height: 8),
                  Text(
                    shop.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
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
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => launchUrl(
                            Uri.parse(
                              'https://www.google.com/maps/dir/?api=1&destination=${shop.latitude},${shop.longitude}',
                            ),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.directions, size: 18),
                          label: const Text('Чиглэл авах'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(
                            '/book',
                            extra: {'shopId': shop.id},
                          ),
                          icon: const Icon(Icons.event_available, size: 18),
                          label: const Text('Цаг захиалах'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SectionHeader(title: 'Үйлчилгээний жагсаалт'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, i) {
              final s = shopServices[i];
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: ServiceCard(service: s),
              );
            }, childCount: shopServices.length),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SectionHeader(title: 'Сэтгэгдэл'),
            ),
          ),
          SliverToBoxAdapter(child: _ReviewsBlock(shopId: shop.id)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SectionHeader(title: 'Энд байгаа сэлбэгүүд'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, i) {
              final p = shopParts[i];
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SparePartCard(part: p, shop: shop),
              );
            }, childCount: shopParts.length),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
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

class _ReviewsBlock extends StatelessWidget {
  const _ReviewsBlock({required this.shopId});
  final String shopId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userRatings,
      builder: (context, _) {
        final myRating = userRatings.value[shopId];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Таны үнэлгээ',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          for (var i = 1; i <= 5; i++)
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                i <= (myRating ?? 0)
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                              ),
                              onPressed: () => rateShop(shopId, i),
                            ),
                          if (myRating != null)
                            Text(
                              ' $myRating/5',
                              style: const TextStyle(fontSize: 13),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              for (final r in demoReviews[shopId] ?? const <ShopReview>[])
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 14,
                              child: Icon(Icons.person, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                r.author,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            StarRating(rating: r.rating.toDouble(), size: 14),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          r.text,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          r.date,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

Widget _headerFallback() => Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.primaryDark, AppColors.primaryBlue],
    ),
  ),
  child: Center(
    child: Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: const Icon(Icons.build_circle, size: 48, color: Colors.white),
    ),
  ),
);
