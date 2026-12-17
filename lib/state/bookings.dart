import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../data/demo_data.dart';

/// Захиалгуудын local store. Бодит API холбогдох хүртэл
/// shared_preferences-д хадгална; бүх бичилт isDemo=true байна.
class BookingStore extends ChangeNotifier {
  final List<Booking> _bookings = [...DemoData.sampleBookings];
  static const _key = 'bookings_v1';
  bool _loaded = false;

  List<Booking> get bookings => List.unmodifiable(_bookings);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? const [];
      _bookings
        ..clear()
        ..addAll(DemoData.sampleBookings)
        ..addAll(raw.map(_fromJson).whereType<Booking>());
      notifyListeners();
    } catch (_) {
      // storage уншиж чадахгүй бол demo өгөгдөлөөр үргэлжилнө
    }
  }

  Booking add(Booking booking) {
    _bookings.insert(0, booking);
    notifyListeners();
    _persist();
    return booking;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userBookings = _bookings
          .where((b) => !DemoData.sampleBookings.any((s) => s.id == b.id))
          .map(_toJson)
          .toList();
      await prefs.setStringList(_key, userBookings);
    } catch (_) {}
  }

  String _toJson(Booking b) => jsonEncode({
    'id': b.id,
    'shopId': b.shopId,
    'shopName': b.shopName,
    'vehicleLabel': b.vehicleLabel,
    'serviceName': b.serviceName,
    'dateLabel': b.dateLabel,
    'timeLabel': b.timeLabel,
    'phone': b.phone,
    'note': b.note,
    'photoPath': b.photoPath,
    'status': b.status.index,
  });

  Booking? _fromJson(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return Booking(
        id: m['id'] as String,
        shopId: m['shopId'] as String,
        shopName: m['shopName'] as String,
        vehicleLabel: m['vehicleLabel'] as String,
        serviceName: m['serviceName'] as String,
        dateLabel: m['dateLabel'] as String,
        timeLabel: m['timeLabel'] as String,
        phone: m['phone'] as String,
        note: m['note'] as String? ?? '',
        photoPath: m['photoPath'] as String?,
        status: BookingStatus.values[m['status'] as int? ?? 0],
        isDemo: true,
      );
    } catch (_) {
      return null;
    }
  }
}

final bookingStore = BookingStore();
