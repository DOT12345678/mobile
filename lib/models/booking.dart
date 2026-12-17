
enum BookingStatus { pending, confirmed, completed, cancelled }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
    BookingStatus.pending => 'Хүлээгдэж байна',
    BookingStatus.confirmed => 'Баталгаажсан',
    BookingStatus.completed => 'Дууссан',
    BookingStatus.cancelled => 'Цуцлагдсан',
  };
}

class Booking {
  const Booking({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.vehicleLabel,
    required this.serviceName,
    required this.dateLabel,
    required this.timeLabel,
    required this.phone,
    required this.note,
    required this.status,
    required this.isDemo,
    this.photoPath,
  });

  final String id;
  final String shopId;
  final String shopName;
  final String vehicleLabel;
  final String serviceName;
  final String dateLabel;
  final String timeLabel;
  final String phone;
  final String note;
  final BookingStatus status;

  /// localStorage-д хадгалагдсан демо захиалга (бодит серверт илгээгдээгүй).
  final bool isDemo;

  /// Хэрэглэгчийн хавсаргасан зургийн локал зам (хаана ч серверт илгээгээгүй).
  final String? photoPath;
}
