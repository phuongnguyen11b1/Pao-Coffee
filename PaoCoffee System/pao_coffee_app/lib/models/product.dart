class Product {
  final int productID;
  final String name;
  final double price;
  final String? imageUrl;
  final bool bestSeller;

  Product({
    required this.productID,
    required this.name,
    required this.price,
    this.imageUrl,
    required this.bestSeller,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productID: json['productID'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageURL'],
      bestSeller: json['bestSeller'],
    );
  }
}