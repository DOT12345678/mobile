enum PartStatus { available, lowStock, outOfStock, onOrder }

class SparePart {
  const SparePart({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.status,
    required this.shopId,
    required this.vehicleIds,
    this.description,
    this.imageAsset,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final PartStatus status;
  final String shopId;
  final List<String> vehicleIds;
  final String? description;
  final String? imageAsset;

  bool get inStock => status == PartStatus.available || status == PartStatus.lowStock;
  bool get isDemo => true; // backend холбогдох хүртэл бүх өгөгдөл демо
}
