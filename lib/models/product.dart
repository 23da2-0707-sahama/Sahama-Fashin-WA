class Product {
  final int id;
  final String name;
  final String image;
  final List<String>? galleryImages;
  final double price;
  final double? originalPrice;
  final String category;
  final String? description;
  final bool isLimited;

  Product({
    required this.id,
    required this.name,
    required this.image,
    this.galleryImages,
    required this.price,
    this.originalPrice,
    required this.category,
    this.description,
    this.isLimited = false,
  });
}
