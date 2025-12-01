import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/cart_item_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double total;
  final String deliveryMethod;
  final String? address;
  final String status;
  final Timestamp orderDate;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.deliveryMethod,
    this.address,
    required this.status,
    required this.orderDate,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'],
      items: (data['items'] as List).map((item) => CartItemModel.fromFirestore(item)).toList(),
      total: (data['total'] as num).toDouble(),
      deliveryMethod: data['deliveryMethod'],
      address: data['address'],
      status: data['status'],
      orderDate: data['orderDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'total': total,
      'deliveryMethod': deliveryMethod,
      'address': address,
      'status': status,
      'orderDate': orderDate,
    };
  }
}