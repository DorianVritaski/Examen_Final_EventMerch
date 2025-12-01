import 'package:cloud_firestore/cloud_firestore.dart';

class EventProductModel {
  final String id;
  final String eventId;
  final String productId;
  final Map<String, int> stock; // Mapa de talla a cantidad, ej: {'S': 50, 'M': 100}
  final bool isActive;

  EventProductModel({
    required this.id,
    required this.eventId,
    required this.productId,
    required this.stock,
    required this.isActive,
  });

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'productId': productId,
      'stock': stock,
      'isActive': isActive,
    };
  }

  factory EventProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return EventProductModel(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      productId: data['productId'] ?? '',
      stock: Map<String, int>.from(data['stock'] ?? {}),
      isActive: data['isActive'] ?? false,
    );
  }
}
