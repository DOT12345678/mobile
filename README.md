# Засвар & Сэлбэг — Flutter App

Монгол Улсын (ялангуяа Улаанбаатар) автомашины засварын газар хайх,
сэлбэгийн үлдэгдэл шалгах, цаг захиалах мобайл аппликейшн.

## Ажиллуулах

```bash
flutter pub get
flutter run            # simulator/emulator-оор
flutter run -d macos   # macOS desktop (maps tile ажиллана)
```

## Демо нэвтрэлт

- Имэйл: аль ч (`user@example.com`)
- Нууц үг: `flutter123`

## Архитектур

- `lib/models/` — RepairShop, SparePart, Vehicle, ServiceItem, Booking
- `lib/data/demo_data.dart` — бүх demo өгөгдөл (ДЕМО ӨГӨГДӨЛ гэж UI-д тэмдэглэгдэнэ)
- `lib/services/` — location (geolocator), repair/part search, booking
- `lib/state/` — auth, saved shops, bookings (shared_preferences), onboarding
- `lib/screens/` — 16 дэлгэц, `lib/router.dart` — go_router + 5 табт navigation
- `lib/theme/` — PRIMARY #142B45, BLUE #2675D8, ORANGE #FF8A32, BG #F5F7FA

## Газрын зураг

`flutter_map` + OpenStreetMap tiles — **API key шаардлагагүй**.
Бодит Google Maps-р шилжих бол `lib/config.dart`-д `GOOGLE_MAPS_API_KEY`
(`--dart-define=GOOGLE_MAPS_API_KEY=...`) нэмэх.

## Байршил

`geolocator` ашиглана. Android manifest + iOS Info.plist-д
зөвшөөрлийн тайлбар хийгдсэн. Зөвшөөрөл байхгүй бол зайг тооцохгүй,
UI-д тайлбар + "Зөвшөөрөл авах" товч харуулна.

## Backend / API

Одоогоор бүх өгөгдөл `demo_data.dart`-д локал байна. Холбох үед:
- `services/repair_service.dart`, `spare_part_service.dart` → REST endpoint-ээр солих
- `state/bookings.dart` → серверт хадгалах
- `isDemo` flag-ийг API өгөгдөлд FALSE болгох

## Чанарын шалгалт

```bash
flutter analyze
flutter test
```
