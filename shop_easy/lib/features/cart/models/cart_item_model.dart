class CartItem {
  final int id;
  final String title;
  final double price;
  final int quantity;
  final double discountPercentage;
  final String thumbnail;

  const CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.quantity,
    required this.discountPercentage,
    required this.thumbnail,
  });

  double get lineTotal => price * quantity;
  double get discountedLineTotal {
    return lineTotal * (1 - discountPercentage / 100);
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      title: title,
      price: price,
      quantity: quantity ?? this.quantity,
      discountPercentage: discountPercentage,
      thumbnail: thumbnail,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return CartItem(
      id: parseInt(json['id']),
      title: json['title'] as String? ?? '',
      price: parseDouble(json['price']),
      quantity: parseInt(json['quantity']),
      discountPercentage: parseDouble(json['discountPercentage']),
      thumbnail: json['thumbnail'] as String? ?? '',
    );
  }
}
