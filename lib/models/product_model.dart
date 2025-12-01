import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String eventId;
  final String category;
  final String color;
  final String size;
  final int stock;
  final String sku;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.eventId,
    required this.category,
    required this.color,
    required this.size,
    required this.stock,
    required this.sku,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'eventId': eventId,
      'category': category,
      'color': color,
      'size': size,
      'stock': stock,
      'sku': sku,
    };
  }

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      eventId: data['eventId'] ?? '',
      category: data['category'] ?? '',
      color: data['color'] ?? '',
      size: data['size'] ?? '',
      stock: data['stock'] ?? 0,
      sku: data['sku'] ?? '',
    );
  }
}
