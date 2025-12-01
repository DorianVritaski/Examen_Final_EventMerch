import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String name;
  final Timestamp date;
  final String location;
  final double ticketPrice;
  final String imageUrl;
  final String eventCode;


  EventModel({
    required this.id,
    required this.name,
    required this.date,
    required this.location,
    required this.ticketPrice,
    required this.imageUrl,
    required this.eventCode,
  });

  // Convertir un objeto EventModel a un mapa para Firestore
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'date': date,
      'location': location,
      'ticketPrice': ticketPrice,
      'imageUrl': imageUrl,
      'eventCode': eventCode,
    };
  }

  // Crear un EventModel desde un documento de Firestore
  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      name: data['name'] ?? '',
      date: data['date'] ?? Timestamp.now(),
      location: data['location'] ?? '',
      ticketPrice: (data['ticketPrice'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      eventCode: data['eventCode'] ?? '',
    );
  }

  // Sobrescribimos el operador de igualdad para que dos EventModel se consideren
  // iguales si tienen el mismo ID.
  @override
  bool operator ==(Object other) => other is EventModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
