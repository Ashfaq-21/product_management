class Order {
  final String id;
  final String status;
  final double total;
  final List<OrderItem> items;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.status,
    required this.total,
    required this.items,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'status': status,
      'total': total,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Order fromMap(Map<String, dynamic> map, List<OrderItem> items) {
    return Order(
      id: map['id'],
      status: map['status'],
      total: map['total'],
      items: items,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class OrderItem {
  final String orderId;
  final String barcode;
  final double quantity;
  final double price;

  OrderItem({
    required this.orderId,
    required this.barcode,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'barcode': barcode,
      'quantity': quantity,
      'price': price,
    };
  }

  static OrderItem fromMap(Map<String, dynamic> map) {
    return OrderItem(
      orderId: map['orderId'],
      barcode: map['barcode'],
      quantity: map['quantity'],
      price: map['price'],
    );
  }
}