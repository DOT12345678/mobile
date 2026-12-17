import '../models/booking.dart';
import '../models/repair_shop.dart';
import '../models/service_item.dart';
import '../models/spare_part.dart';
import '../models/vehicle.dart';

/// Бүх өгөгдөл нь ДЕМО. Бодит backend холбогдох хүртэл
/// UI-д "ДЕМО ӨГӨГДӨЛ" гэж тодорхой тэмдэглэгдэнэ.
class DemoData {
  DemoData._();

  static const List<Vehicle> vehicles = [
    Vehicle(
      id: 'toyota_prius_20',
      brand: 'Toyota',
      model: 'Prius',
      yearRange: '2010–2015',
    ),
    Vehicle(
      id: 'toyota_prius_30',
      brand: 'Toyota',
      model: 'Prius',
      yearRange: '2016–2022',
    ),
    Vehicle(
      id: 'toyota_aqua',
      brand: 'Toyota',
      model: 'Aqua',
      yearRange: '2012–2021',
    ),
    Vehicle(
      id: 'toyota_harrier',
      brand: 'Toyota',
      model: 'Harrier',
      yearRange: '2013–2020',
    ),
    Vehicle(
      id: 'toyota_land_cruiser',
      brand: 'Toyota',
      model: 'Land Cruiser',
      yearRange: '2008–2021',
    ),
    Vehicle(
      id: 'honda_fit',
      brand: 'Honda',
      model: 'Fit',
      yearRange: '2007–2020',
    ),
    Vehicle(
      id: 'nissan_xtrail',
      brand: 'Nissan',
      model: 'X-Trail',
      yearRange: '2007–2022',
    ),
  ];

  static Vehicle? vehicleById(String id) {
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  static const List<RepairShop> shops = [
    RepairShop(
      id: 'shop_bz',
      name: 'Баянзүрх Авто Засвар',
      address: 'Баянзүрх дүүрэг, 3-р хороо, Бага тойруу 12',
      district: 'Баянзүрх',
      phone: '+976 9911 2233',
      rating: 4.6,
      ratingCount: 87,
      workingHours: '09:00–19:00',
      description:
          'Япон хуучинтийн автомашины хөдөлгүүр, хурдны хайрцаг, тоормосны гүнзгий засвар. Компьютер оношилгооны станцтай.',
      latitude: 47.9218,
      longitude: 106.9375,
      serviceIds: ['engine', 'transmission', 'brakes', 'oil', 'diagnostics_computer'],
      isDemo: true,
      imageAsset: 'assets/images/shops/shop_bz.png',
    ),
    RepairShop(
      id: 'shop_sk',
      name: 'Сүхбаатар Мотор Сервис',
      address: 'Сүхбаатар дүүрэг, 1-р хороо, Энхтайвны өргөн 15',
      district: 'Сүхбаатар',
      phone: '+976 8877 6655',
      rating: 4.3,
      ratingCount: 54,
      workingHours: '08:00–20:00',
      description:
          'Бүх маркын автомашинд зориулсан томоохон сервис центр. Кузов засвар, цонх, гэрэл засвар.',
      latitude: 47.9152,
      longitude: 106.9034,
      serviceIds: ['body', 'electrical', 'tires', 'oil', 'cooling'],
      isDemo: true,
      imageAsset: 'assets/images/shops/shop_sk.png',
    ),
    RepairShop(
      id: 'shop_kh',
      name: 'Хан-Уул Авто Дэлгүүр',
      address: 'Хан-Уул дүүрэг, 11-р хороо, 3-р хороолол 21',
      district: 'Хан-Уул',
      phone: '+976 9900 1122',
      rating: 4.8,
      ratingCount: 132,
      workingHours: '09:00–21:00',
      description:
          'Toyota, Honda, Nissan брэндийн сэлбэгийн бүтэн сонголттой дэлгүүр. Оригинал болон сөрөг сэлбэг.',
      latitude: 47.9345,
      longitude: 106.8452,
      serviceIds: ['oil', 'tires', 'diagnostics_electrical', 'engine'],
      isDemo: true,
      imageAsset: 'assets/images/shops/shop_kh.png',
    ),
    RepairShop(
      id: 'shop_song',
      name: 'Сонгинохайрхан Сэлбэг & Засвар',
      address: 'Сонгинохайрхан дүүрэг, 14-р хороо, Замын 8',
      district: 'Сонгинохайрхан',
      phone: '+976 8855 4433',
      rating: 4.1,
      ratingCount: 41,
      workingHours: '10:00–18:00',
      description:
          'Замын хажуугийн байршилтай. Хямд үнийн сэлбэг, явах эд ангийн засвар. Ажиллах цаг богино.',
      latitude: 47.9120,
      longitude: 106.8840,
      serviceIds: ['drivetrain', 'tires', 'engine', 'brakes'],
      isDemo: true,
      imageAsset: 'assets/images/shops/shop_song.png',
    ),
    RepairShop(
      id: 'shop_toyota',
      name: 'Toyota Service UB',
      address: 'Чингэлтэй дүүрэг, 1-р хороо, Баруун примөр 44',
      district: 'Чингэлтэй',
      phone: '+976 7711 9900',
      rating: 4.9,
      ratingCount: 210,
      workingHours: '08:30–19:30',
      description:
          'Toyota мэргэшсэн сервис. Prius, Aqua, Harrier загварын мэргэжлийн засвар.',
      latitude: 47.9055,
      longitude: 106.9512,
      serviceIds: ['engine', 'transmission', 'diagnostics_computer', 'cooling', 'oil'],
      isDemo: true,
      imageAsset: 'assets/images/shops/shop_toyota.png',
    ),
    RepairShop(
      id: 'shop_gun',
      name: 'Гүнтэл Сэлбэг Дэлгүүр',
      address: 'Гүнтэл дүүрэг, 20-р хороо, Өнгөт ханан 5',
      district: 'Гүнтэл',
      phone: '+976 8870 5566',
      rating: 3.9,
      ratingCount: 28,
      workingHours: '09:00–18:00',
      description:
          'Хуучин автомашины орлон сэлбэгүүд. Хямд ээлжит сэлбэгийн сонголт их.',
      latitude: 47.9450,
      longitude: 106.8150,
      serviceIds: ['tires', 'brakes', 'body', 'drivetrain'],
      isDemo: true,
      imageAsset: 'assets/images/shops/shop_gun.png',
    ),
  ];

  static RepairShop? shopById(String id) {
    for (final s in shops) {
      if (s.id == id) return s;
    }
    return null;
  }

  static const List<ServiceItem> services = [
    ServiceItem(
      id: 'engine',
      name: 'Хөдөлгүүрийн засвар',
      description: 'Хөдөлгүүрийн оношилгоо, засвар, тохируулга, сэлбэг солих.',
      iconName: 'engine',
      priceFrom: 150000,
      priceTo: 2500000,
    ),
    ServiceItem(
      id: 'drivetrain',
      name: 'Явах эд ангийн засвар',
      description: 'Мөрдөгч зангилаа, каток, живод, шингэн солих.',
      iconName: 'cogs',
      priceFrom: 80000,
      priceTo: 900000,
    ),
    ServiceItem(
      id: 'oil',
      name: 'Тос, шингэн солих',
      description: 'Хөдөлгүүрийн тос, тосны шүүлтүүр, агаарын шүүлтүүр солих.',
      iconName: 'oil',
      priceFrom: 60000,
      priceTo: 180000,
    ),
    ServiceItem(
      id: 'tires',
      name: 'Дугуй засвар',
      description: 'Дугуй балансжуулах, суулгах, цууралт засах, цуур солих.',
      iconName: 'tire',
      priceFrom: 40000,
      priceTo: 500000,
    ),
    ServiceItem(
      id: 'brakes',
      name: 'Тормосны систем',
      description: 'Тормосны налуу, тормосны диск, шингэн солих.',
      iconName: 'disc',
      priceFrom: 50000,
      priceTo: 600000,
    ),
    ServiceItem(
      id: 'diagnostics_electrical',
      name: 'Цахилгаан оношилгоо',
      description: 'Аккумулятор, генератор, стартер, гэрэл, шилжүүлэгч шалгах.',
      iconName: 'bolt',
      priceFrom: 30000,
      priceTo: 400000,
    ),
    ServiceItem(
      id: 'diagnostics_computer',
      name: 'Компьютер оношилгоо',
      description: 'OBD-II уншилт, алдааны код, хяналтын модуль шалгах.',
      iconName: 'memory',
      priceFrom: 40000,
      priceTo: 250000,
    ),
    ServiceItem(
      id: 'body',
      name: 'Кузов засвар',
      description: 'Толь, цонх, хаалга, засвар, будах.',
      iconName: 'car',
      priceFrom: 100000,
      priceTo: 3000000,
    ),
    ServiceItem(
      id: 'cooling',
      name: 'Хөргөлтийн систем',
      description: 'Радиатор, термостат, хөргөлтийн шингэн солих.',
      iconName: 'coolant',
      priceFrom: 50000,
      priceTo: 700000,
    ),
    ServiceItem(
      id: 'transmission',
      name: 'Хурдны хайрцгийн засвар',
      description: 'Хурдны хайрцаг (AT/MT), засвар, шингэн солих.',
      iconName: 'gear',
      priceFrom: 200000,
      priceTo: 4000000,
    ),
  ];

  static ServiceItem? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }

  static const List<SparePart> parts = [
    SparePart(
      id: 'p_oil_filter_prius',
      name: 'Тосны шүүлтүүр (Prius)',
      category: 'Тосны систем',
      price: 18000,
      stock: 24,
      status: PartStatus.available,
      shopId: 'shop_bz',
      vehicleIds: ['toyota_prius_20', 'toyota_prius_30', 'toyota_aqua'],
      description: 'Оригинал картридж маягийн тосны шүүлтүүр.',
      imageAsset: 'assets/images/categories/oil.png',
    ),
    SparePart(
      id: 'p_air_filter_fit',
      name: 'Агаарын шүүлтүүр (Fit)',
      category: 'Агаарын систем',
      price: 22000,
      stock: 6,
      status: PartStatus.lowStock,
      shopId: 'shop_kh',
      vehicleIds: ['honda_fit'],
      imageAsset: 'assets/images/categories/engine.png',
    ),
    SparePart(
      id: 'p_brake_pads_xtrail',
      name: 'Тормосны пад (X-Trail)',
      category: 'Тормосны систем',
      price: 95000,
      stock: 0,
      status: PartStatus.outOfStock,
      shopId: 'shop_song',
      vehicleIds: ['nissan_xtrail'],
      description: 'Байхгүй — ойрхон өөр нийлүүлэгч хайх боломжтой.',
      imageAsset: 'assets/images/categories/brakes.png',
    ),
    SparePart(
      id: 'p_battery_prius',
      name: 'Аккумулятор 60Ah (Prius)',
      category: 'Цахилгаан',
      price: 480000,
      stock: 8,
      status: PartStatus.available,
      shopId: 'shop_toyota',
      vehicleIds: ['toyota_prius_20', 'toyota_prius_30', 'toyota_aqua'],
      imageAsset: 'assets/images/categories/diagnostics_electrical.png',
    ),
    SparePart(
      id: 'p_spark_plug_harrier',
      name: 'Свеча багц 4ш (Harrier)',
      category: 'Хөдөлгүүр',
      price: 65000,
      stock: 12,
      status: PartStatus.available,
      shopId: 'shop_kh',
      vehicleIds: ['toyota_harrier'],
      imageAsset: 'assets/images/categories/engine.png',
    ),
    SparePart(
      id: 'p_tire_16',
      name: 'Дугуй 205/55 R16',
      category: 'Дугуй',
      price: 320000,
      stock: 15,
      status: PartStatus.available,
      shopId: 'shop_sk',
      vehicleIds: [
        'toyota_prius_20',
        'toyota_prius_30',
        'toyota_aqua',
        'honda_fit',
      ],
      imageAsset: 'assets/images/categories/tires.png',
    ),
    SparePart(
      id: 'p_front_bumper_lc',
      name: 'Урд bumpер (Land Cruiser)',
      category: 'Кузов',
      price: 850000,
      stock: 0,
      status: PartStatus.onOrder,
      shopId: 'shop_toyota',
      vehicleIds: ['toyota_land_cruiser'],
      description: 'Захиалгын журмаар 5–10 хоногт ирнэ.',
      imageAsset: 'assets/images/categories/body.png',
    ),
    SparePart(
      id: 'p_shock_lc',
      name: 'Шокжигч (Land Cruiser)',
      category: 'Явах эд анги',
      price: 280000,
      stock: 4,
      status: PartStatus.lowStock,
      shopId: 'shop_gun',
      vehicleIds: ['toyota_land_cruiser'],
      imageAsset: 'assets/images/categories/drivetrain.png',
    ),
    SparePart(
      id: 'p_oil_change_kit',
      name: 'Тос солих бүрдэл (Aqua)',
      category: 'Тосны систем',
      price: 120000,
      stock: 20,
      status: PartStatus.available,
      shopId: 'shop_bz',
      vehicleIds: ['toyota_aqua', 'toyota_prius_30'],
      imageAsset: 'assets/images/categories/oil.png',
    ),
    SparePart(
      id: 'p_alternator_fit',
      name: 'Генератор (Fit)',
      category: 'Цахилгаан',
      price: 650000,
      stock: 0,
      status: PartStatus.onOrder,
      shopId: 'shop_song',
      vehicleIds: ['honda_fit'],
      description: 'Захиалгын журмаар 7–14 хоногт ирнэ.',
      imageAsset: 'assets/images/categories/diagnostics_electrical.png',
    ),
    SparePart(
      id: 'p_headlight_prius',
      name: 'Урд гэрэл (Prius 30)',
      category: 'Цахилгаан',
      price: 410000,
      stock: 3,
      status: PartStatus.lowStock,
      shopId: 'shop_sk',
      vehicleIds: ['toyota_prius_30'],
      imageAsset: 'assets/images/categories/diagnostics_electrical.png',
    ),
    SparePart(
      id: 'p_wiper_blade',
      name: 'Цонхны шүр (бүх марки)',
      category: 'Тосны систем',
      price: 15000,
      stock: 40,
      status: PartStatus.available,
      shopId: 'shop_kh',
      vehicleIds: [
        'toyota_prius_20',
        'toyota_prius_30',
        'toyota_aqua',
        'toyota_harrier',
        'toyota_land_cruiser',
        'honda_fit',
        'nissan_xtrail',
      ],
      imageAsset: 'assets/images/categories/body.png',
    ),
  ];

  static RepairShop? partShop(SparePart part) => shopById(part.shopId);

  static const List<Booking> sampleBookings = [
    Booking(
      id: 'BK-1042',
      shopId: 'shop_toyota',
      shopName: 'Toyota Service UB',
      vehicleLabel: 'Toyota Prius 2018',
      serviceName: 'Тос, шингэн солих',
      dateLabel: '2026-12-12',
      timeLabel: '10:30',
      phone: '99112233',
      note: '80,000 км travelled',
      status: BookingStatus.confirmed,
      isDemo: true,
    ),
    Booking(
      id: 'BK-0987',
      shopId: 'shop_bz',
      shopName: 'Баянзүрх Авто Засвар',
      vehicleLabel: 'Honda Fit 2015',
      serviceName: 'Компьютер оношилгоо',
      dateLabel: '2026-12-05',
      timeLabel: '15:00',
      phone: '99112233',
      note: 'Check engine light',
      status: BookingStatus.completed,
      isDemo: true,
    ),
  ];
}
