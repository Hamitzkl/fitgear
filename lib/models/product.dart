class Product {
  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    name: json['name'] as String,
    category: json['category'] as String,
    price: json['price'] as int,
    description: json['description'] as String,
    image: json['image'] as String,
  );

  final String name;
  final String category;
  final int price;
  final String description;
  final String image;

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'price': price,
    'description': description,
    'image': image,
  };
}
