import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  final String id;
  final String eventId;
  final String eventName;
  final double price;
  final Timestamp purchaseDate;

  TicketModel({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.price,
    required this.purchaseDate,
  });

  factory TicketModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TicketModel(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      eventName: data['eventName'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      purchaseDate: data['purchaseDate'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'eventName': eventName,
      'price': price,
      'purchaseDate': purchaseDate,
    };
  }
}