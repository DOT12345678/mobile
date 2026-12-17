import '../utils/geo.dart';

class RepairShop {
  const RepairShop({
    required this.id,
    required this.name,
    required this.address,
    required this.district,
    required this.phone,
    required this.rating,
    required this.ratingCount,
    required this.workingHours,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.serviceIds,
    required this.isDemo,
    this.imageAsset,
  });

  final String id;
  final String name;
  final String address;
  final String district;
  final String phone;
  final double rating;
  final int ratingCount;
  final String workingHours;
  final String description;
  final double latitude;
  final double longitude;
  final List<String> serviceIds;

  /// Бодит серверээс ирээгүй бол true — UI-д "ДЕМО ӨГӨГДӨЛ" гэж тэмдэглэнэ.
  final bool isDemo;
  final String? imageAsset;

  bool get hasLocation => latitude != 0 && longitude != 0;
}

/// Хэрэглэгчийн байршлаас тооцсон зайг агуулсан shop.
class NearbyShop {
  const NearbyShop({required this.shop, required this.distanceKm});
  final RepairShop shop;
  final double distanceKm;

  /// Зайг байршлын зөвшөөрөлгүй эсвэл байршил байхгүй үед null байна.
  static NearbyShop? of(RepairShop shop, double? userLat, double? userLng) {
    if (userLat == null || userLng == null || !shop.hasLocation) return null;
    final km = haversineKm(userLat, userLng, shop.latitude, shop.longitude);
    return NearbyShop(shop: shop, distanceKm: km);
  }
}
