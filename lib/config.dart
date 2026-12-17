import 'package:flutter/foundation.dart';

/// Google Maps Static API ашиглахад шаардлагатай API key.
/// --- Android: android/app/src/main/AndroidManifest.xml дотор
///     meta-data android:name="com.google.android.geo.API_KEY" нэмж,
///     android/app/build.gradle дотор manifestPlaceholders тохируулна.
/// --- iOS: ios/Runner/AppDelegate.swift эсвэл Info.plist-ээр
///     GMSServicesprovideAPIKey(...) дуудна.
/// Key байхгүй үед focusLock 앱 ажиллана, interactive map нь OSM (flutter_map)-аар
/// ажиллах тул API key заавал шаардлагагүй.
const googleMapsApiKey = String.fromEnvironment(
  'GOOGLE_MAPS_API_KEY',
  defaultValue: '',
);

const nominatimUserAgent =
    'avtoservice_mn/1.0 (Flutter app; com.example.flutter_application_1)';

bool get locationSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows);
