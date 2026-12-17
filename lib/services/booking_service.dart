import '../data/demo_data.dart';
import '../models/booking.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';
import '../state/bookings.dart';

/// Цаг захиалгын бизнес логик. Бодит API холбогдох хүртэл
/// local store-д хадгална.
class BookingService {
  BookingService._();

  static String nextBookingId() {
    final max = bookingStore.bookings
        .map((b) => int.tryParse(b.id.replaceAll(RegExp(r'\D'), '')) ?? 0)
        .fold(0, (a, b) => a > b ? a : b);
    return 'BK-${max + 1}';
  }

  /// Захиалга үүсгэж local store-д хадгална.
  /// [shopId] null байж болох (зөвхөн service_id-г шууд сонгосон тохиолдол).
  static Booking create({
    required String shopId,
    required String shopName,
    required Vehicle? vehicle,
    required ServiceItem service,
    required String dateLabel,
    required String timeLabel,
    required String phone,
    required String note,
    String? photoPath,
  }) {
    final booking = Booking(
      id: nextBookingId(),
      shopId: shopId,
      shopName: shopName,
      vehicleLabel: vehicle?.label ?? 'Тодорхойгүй',
      serviceName: service.name,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      phone: phone,
      note: note,
      status: BookingStatus.pending,
      isDemo: true,
      photoPath: photoPath,
    );
    return bookingStore.add(booking);
  }

  static String shopNameOf(String shopId) =>
      DemoData.shopById(shopId)?.name ?? shopId;
}
