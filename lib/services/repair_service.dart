import '../data/demo_data.dart';
import '../models/repair_shop.dart';
import '../models/spare_part.dart';
import '../models/service_item.dart';
import '../utils/geo.dart';

/// Засварынkeyeential өгөгдлийн фильтрлэлт.
/// Бодит API холбогдох хүртэл demo_data.dart-ыг уншина.
class RepairService {
  RepairService._();

  /// Хайлтын query + үйлчилгээ + дүүрэг + зайгаар шүүх.
  /// [sortByDistance] true үед зай ascending; зайг зөвхөн location
  /// байршил байгаа үед л тооцно.
  static List<NearbyShop> searchShops({
    String query = '',
    String? serviceId,
    String? district,
    bool sortByDistance = false,
    double? userLat,
    double? userLng,
  }) {
    final q = query.trim().toLowerCase();
    final result = <NearbyShop>[];
    for (final shop in DemoData.shops) {
      if (serviceId != null && !shop.serviceIds.contains(serviceId)) continue;
      if (district != null && district != 'Бүгд' && shop.district != district) {
        continue;
      }
      if (q.isNotEmpty &&
          !shop.name.toLowerCase().contains(q) &&
          !shop.address.toLowerCase().contains(q) &&
          !shop.district.toLowerCase().contains(q)) {
        continue;
      }
      final near = NearbyShop.of(shop, userLat, userLng);
      if (near != null) {
        result.add(near);
      } else {
        // Байршил unknow бол зайгүйгээр жагсаана
        result.add(NearbyShop(shop: shop, distanceKm: -1));
      }
    }
    if (sortByDistance) {
      result.sort((a, b) {
        final da = a.distanceKm < 0 ? double.infinity : a.distanceKm;
        final db = b.distanceKm < 0 ? double.infinity : b.distanceKm;
        return da.compareTo(db);
      });
    } else {
      result.sort((a, b) => b.shop.rating.compareTo(a.shop.rating));
    }
    return result;
  }

  static List<RepairShop> allShops() => List.unmodifiable(DemoData.shops);

  static List<ServiceItem> allServices() => List.unmodifiable(DemoData.services);

  static List<RepairShop> shopsForService(String serviceId) =>
      DemoData.shops.where((s) => s.serviceIds.contains(serviceId)).toList();

  static List<String> districts() =>
      DemoData.shops.map((s) => s.district).toSet().toList()..sort();

  static String distanceLabel(NearbyShop near) =>
      near.distanceKm < 0 ? '' : formatDistance(near.distanceKm);
}

/// Сэлбэгийн хайлт болон үлдэгдлийн төлөв.
class SparePartService {
  SparePartService._();

  static List<SparePart> search({
    String query = '',
    String? vehicleId,
    String? category,
    PartStatus? status,
  }) {
    final q = query.trim().toLowerCase();
    return DemoData.parts.where((p) {
      if (vehicleId != null && !p.vehicleIds.contains(vehicleId)) return false;
      if (category != null &&
          category != 'Бүгд' &&
          p.category != category) {
        return false;
      }
      if (status != null && p.status != status) return false;
      if (q.isNotEmpty &&
          !p.name.toLowerCase().contains(q) &&
          !p.category.toLowerCase().contains(q) &&
          !(p.description ?? '').toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Ижил сэлбэгийн ашиг байж болох бусад нийлүүлэгчид (status != outOfStock).
  static List<SparePart> alternativesFor(SparePart part) => DemoData.parts
      .where(
        (p) =>
            p.id != part.id &&
            p.name
                .toLowerCase()
                .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
                .contains(
                  part.name
                      .toLowerCase()
                      .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
                      .split(' ')
                      .first,
                ) &&
            p.status != PartStatus.outOfStock,
      )
      .toList();

  static List<String> categories() =>
      DemoData.parts.map((p) => p.category).toSet().toList()..sort();

  static int countByStatus(PartStatus status) =>
      DemoData.parts.where((p) => p.status == status).length;
}
