class Product {
  final String barcode;
  final String name;
  final double mrp;
  final double discount;
  final double price;
  final String category;
  final String status; // 'paid' or 'pending'

  Product({
    
    required this.barcode,
    required this.name,
    required this.mrp,
    required this.discount,
    required this.price,
    required this.category,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'barcode': barcode,
      'name': name,
      'mrp': mrp,
      'discount': discount,
      'price': price,
      'category': category,
      'status': status,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      barcode: map['barcode'],
      name: map['name'],
      mrp: map['mrp'],
      discount: map['discount'],
      price: map['price'],
      category: map['category'],
      status: map['status'],
    );
  }

  Product copyWith({
    String? barcode,
    String? name,
    double? mrp,
    double? discount,
    double? price,
    String? category,
    String? status,
  }) {
    return Product(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      mrp: mrp ?? this.mrp,
      discount: discount ?? this.discount,
      price: price ?? this.price,
      category: category ?? this.category,
      status: status ?? this.status,
    );
  }
}
