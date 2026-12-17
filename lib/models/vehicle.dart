class Vehicle {
  const Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.yearRange,
  });

  final String id;
  final String brand;
  final String model;
  final String yearRange;

  String get label => '$brand $model $yearRange';
}
