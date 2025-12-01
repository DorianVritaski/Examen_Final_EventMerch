import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/event_model.dart';

class TicketController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener la referencia a la colección de tickets de un usuario
  CollectionReference _getTicketsCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('tickets');
  }

  // "Comprar" un ticket y guardarlo en Firestore
  Future<String?> purchaseTicket(String userId, EventModel event) async {
    try {
      await _getTicketsCollection(userId).add({
        'eventId': event.id,
        'eventName': event.name,
        'price': event.ticketPrice,
        'purchaseDate': Timestamp.now(),
      });
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }

  // Obtener el stream de los tickets de un usuario
  Stream<QuerySnapshot> getTicketsStream(String userId) {
    return _getTicketsCollection(userId)
        .orderBy('purchaseDate', descending: true)
        .snapshots();
  }
}