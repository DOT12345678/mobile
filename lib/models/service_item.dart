class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    this.priceFrom,
    this.priceTo,
    this.isPriceDemo = true,
  });

  final String id;
  final String name;
  final String description;
  final String iconName;

  /// Үнийн жишээ утгууд. Бодит үнийн API холбогдох хүртэл жишээ байна.
  final int? priceFrom;
  final int? priceTo;
  final bool isPriceDemo;

  String get priceLabel {
    if (priceFrom == null) return 'Шалтгаанаас хамаарна';
    if (priceTo == null || priceTo == priceFrom) return '${priceFrom!}₮';
    return '${priceFrom!}₮ – ${priceTo!}₮';
  }

  bool get hasPriceRange => priceFrom != null && priceTo != null && priceTo != priceFrom;
}
