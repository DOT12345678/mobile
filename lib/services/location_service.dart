import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../utils/geo.dart';

enum LocationStatus { unknown, requesting, granted, denied, deniedForever, unavailable }

/// Хэрэглэгчийн байршил. Зөвшөөрөл байхгүй бол зайг тооцохгүй —
/// UI-д "байршил unknow" гэж харуулна (зохиомлоор зай гаргахгүй).
class LocationState extends ChangeNotifier {
  LocationStatus _status = LocationStatus.unknown;
  double? _lat;
  double? _lng;

  LocationStatus get status => _status;
  double? get lat => _lat;
  double? get lng => _lng;
  bool get hasPosition => _lat != null && _lng != null;
  bool get permissionDenied =>
      _status == LocationStatus.denied || _status == LocationStatus.deniedForever;

  Future<void> request() async {
    if (!locationSupported) {
      _status = LocationStatus.unavailable;
      notifyListeners();
      return;
    }
    _status = LocationStatus.requesting;
    notifyListeners();
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        _status = LocationStatus.deniedForever;
        notifyListeners();
        return;
      }
      if (perm == LocationPermission.denied) {
        _status = LocationStatus.denied;
        notifyListeners();
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;
      _status = LocationStatus.granted;
    } on TimeoutException {
      // timeout бол сүүлийн мэдэгдэх байршлыг авна
      await _tryLastKnown();
    } catch (_) {
      await _tryLastKnown();
    }
    notifyListeners();
  }

  Future<void> _tryLastKnown() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        _lat = last.latitude;
        _lng = last.longitude;
        _status = LocationStatus.granted;
        return;
      }
    } catch (_) {}
    if (_status == LocationStatus.requesting) _status = LocationStatus.denied;
  }

  /// Системийн location тохиргоог нээх (denied үед).
  /// macOS дээр Geolocator.openAppSettings() ажилладаггүй тул
  /// System Settings-ийн Location Services хэсгийг шууд нээнэ.
  Future<void> openSettings() async {
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      final uri = Uri.parse(
        'x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_LocationServices',
      );
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          return;
        }
      } catch (_) {}
      final fallback = Uri.parse(
        'x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices',
      );
      try {
        if (await canLaunchUrl(fallback)) {
          await launchUrl(fallback);
          return;
        }
      } catch (_) {}
    }
    await Geolocator.openAppSettings();
  }

  void clear() {
    _status = LocationStatus.unknown;
    _lat = null;
    _lng = null;
    notifyListeners();
  }
}

final locationState = LocationState();

/// Байршил байхгүй үед Улаанбаатарын төвд кижлцүүлнэ (зөвхөн картыг симуляцч үзүүлэхэд).
LatLng demoCenterIfNoLocation(LocationState s) =>
    s.hasPosition
        ? LatLng(s.lat!, s.lng!)
        : const LatLng(ubLatitude, ubLongitude);
