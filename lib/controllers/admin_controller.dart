import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/models/event_product_model.dart';
import 'package:app_movil_1/models/product_model.dart';

class AdminController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Añadir un nuevo evento a Firestore
  Future<String?> addEvent(EventModel event) async {
    try {
      await _firestore.collection('events').add(event.toJson());
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message; // Devuelve el mensaje de error
    }
  }

  // Obtener un stream de todos los eventos, ordenados por fecha descendente
  Stream<QuerySnapshot> getEventsStream() {
    return _firestore.collection('events').orderBy('date', descending: true).snapshots();
  }

  // Obtener un stream de los productos asociados a un evento específico
  Stream<QuerySnapshot> getEventProductsStream(String eventId) {
    return _firestore
        .collection('event_products')
        .where('eventId', isEqualTo: eventId)
        .snapshots();
  }

  // Obtener una lista de todos los productos del catálogo general
  Future<List<ProductModel>> getCatalogProducts() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('products').get();
      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    } catch (e) {
      print("Error al obtener productos del catálogo: $e");
      return [];
    }
  }

  // Vincular un producto a un evento con su stock
  Future<String?> linkProductToEvent(EventProductModel eventProduct) async {
    try {
      await _firestore.collection('event_products').add(eventProduct.toJson());
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }

  // Actualizar los detalles de un evento existente
  Future<String?> updateEvent(EventModel event) async {
    try {
      await _firestore.collection('events').doc(event.id).update(event.toJson());
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }

  // Obtener una lista de todos los eventos (no un stream)
  Future<List<EventModel>> getEventsList() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('events').get();
      return snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
    } catch (e) {
      print("Error al obtener la lista de eventos: $e");
      return [];
    }
  }

  // Obtener un stream de las variantes de producto para un evento específico
  Stream<QuerySnapshot> getProductVariantsForEventStream(String eventId) {
    return _firestore
        .collection('products')
        .where('eventId', isEqualTo: eventId)
        .snapshots();
  }

  // Eliminar un evento y todas sus variantes de producto asociadas
  Future<String?> deleteEvent(String eventId) async {
    try {
      // Iniciar una escritura por lotes para asegurar que todas las operaciones se completen o ninguna lo haga.
      WriteBatch batch = _firestore.batch();

      // 1. Encontrar y marcar para eliminar todas las variantes de producto asociadas al evento.
      QuerySnapshot productSnapshot = await _firestore.collection('products').where('eventId', isEqualTo: eventId).get();
      for (var doc in productSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 2. Marcar para eliminar el documento del evento.
      DocumentReference eventRef = _firestore.collection('events').doc(eventId);
      batch.delete(eventRef);

      // 3. Ejecutar todas las operaciones en el lote.
      await batch.commit();
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }
}
