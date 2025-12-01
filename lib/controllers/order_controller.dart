import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/cart_item_model.dart';

class OrderController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Crear un nuevo pedido
  Future<String?> createOrder({
    required String userId,
    required List<CartItemModel> items,
    required double total,
    required String deliveryMethod,
    String? address,
  }) async {
    try {
      WriteBatch batch = _firestore.batch();

      // 1. Crear el nuevo documento de pedido
      DocumentReference orderRef = _firestore.collection('orders').doc();
      batch.set(orderRef, {
        'userId': userId,
        'items': items.map((item) => item.toJson()).toList(),
        'total': total,
        'deliveryMethod': deliveryMethod,
        'address': address,
        'status': 'Procesando',
        'orderDate': Timestamp.now(),
      });

      // 2. Actualizar el stock de cada producto
      for (var item in items) {
        DocumentReference productRef = _firestore.collection('products').doc(item.productId);
        batch.update(productRef, {'stock': FieldValue.increment(-item.quantity)});
      }

      // 3. Vaciar el carrito del usuario
      CollectionReference cartRef = _firestore.collection('users').doc(userId).collection('cart');
      QuerySnapshot cartSnapshot = await cartRef.get();
      for (var doc in cartSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Ejecutar todas las operaciones
      await batch.commit();
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }

  // Obtener el stream de los pedidos de un usuario
  Stream<QuerySnapshot> getOrdersStream(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots();
  }
}