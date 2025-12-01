import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/product_model.dart';

class ProductController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> addProduct(ProductModel product) async {
    try {
      await _firestore.collection('products').add(product.toJson());
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message; // Devuelve el mensaje de error
    }
  }

  Stream<QuerySnapshot> getProductsStream() {
    return _firestore.collection('products').snapshots();
  }

  // Actualizar una variante de producto existente
  Future<String?> updateProduct(ProductModel product) async {
    try {
      await _firestore.collection('products').doc(product.id).update(product.toJson());
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }

  // Eliminar una variante de producto
  Future<String?> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
      return null; // Éxito
    } on FirebaseException catch (e) {
      return e.message;
    }
  }
}
