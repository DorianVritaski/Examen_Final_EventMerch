import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/product_model.dart';

class CartController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener la referencia a la colección del carrito de un usuario
  CollectionReference _getCartCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('cart');
  }

  // Añadir un producto al carrito
  Future<String> addProductToCart(String userId, ProductModel product) async {
    try {
      final cartRef = _getCartCollection(userId).doc(product.id);
      final doc = await cartRef.get();

      if (product.stock <= 0) {
        return "Este producto no tiene stock.";
      }

      if (doc.exists) {
        // El producto ya está en el carrito, actualizamos la cantidad
        int currentQuantity = doc.get('quantity');
        if (currentQuantity >= 3) {
          return "Ya tienes el máximo de 3 unidades por artículo.";
        }
        if (currentQuantity >= product.stock) {
          return "No hay más stock disponible para este producto.";
        }
        await cartRef.update({'quantity': currentQuantity + 1});
        return "Se añadió otra unidad al carrito.";
      } else {
        // El producto no está en el carrito, lo añadimos
        await cartRef.set({
          'productId': product.id,
          'name': product.name,
          'imageUrl': product.imageUrl,
          'price': product.price,
          'quantity': 1,
        });
        return "Producto añadido al carrito.";
      }
    } catch (e) {
      return "Error al añadir el producto: $e";
    }
  }

  // Obtener el stream del carrito
  Stream<QuerySnapshot> getCartStream(String userId) {
    return _getCartCollection(userId).snapshots();
  }

  // Actualizar la cantidad de un ítem
  Future<void> updateCartItemQuantity(String userId, String productId, int quantity) async {
    if (quantity > 0) {
      await _getCartCollection(userId).doc(productId).update({'quantity': quantity});
    } else {
      // Si la cantidad es 0 o menos, eliminamos el ítem
      await removeCartItem(userId, productId);
    }
  }

  // Eliminar un ítem del carrito
  Future<void> removeCartItem(String userId, String productId) async {
    await _getCartCollection(userId).doc(productId).delete();
  }

  // Vaciar todo el carrito
  Future<void> clearCart(String userId) async {
    final cartSnapshot = await _getCartCollection(userId).get();
    WriteBatch batch = _firestore.batch();
    for (var doc in cartSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}