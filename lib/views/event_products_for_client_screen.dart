import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/models/product_model.dart';
import 'package:app_movil_1/controllers/cart_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventProductsForClientScreen extends StatelessWidget {
  final EventModel event;
  const EventProductsForClientScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final AdminController adminController = AdminController();
    final CartController cartController = CartController();
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(event.name),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: adminController.getProductVariantsForEventStream(event.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay productos disponibles para este evento.'),
            );
          }

          final products = snapshot.data!.docs.map((doc) {
            return ProductModel.fromFirestore(doc);
          }).toList();

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2 / 3,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  onTap: () {
                    // Podríamos navegar a una vista de detalle del producto aquí en el futuro
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(child: Icon(Icons.broken_image, color: Colors.grey));
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Talla: ${product.size}', style: TextStyle(fontSize: 12, color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                          ],
                        ),
                      ),
                      // Botón de añadir al carrito
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.add_shopping_cart, size: 16),
                          label: const Text('Añadir', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: product.stock > 0 ? Theme.of(context).colorScheme.primary : Colors.grey),
                            foregroundColor: product.stock > 0 ? Theme.of(context).colorScheme.primary : Colors.grey,
                          ),
                          onPressed: product.stock > 0 && userId != null
                              ? () async {
                                  final message = await cartController.addProductToCart(userId, product);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
                                  );
                                }
                              : null, // Deshabilita el botón si no hay stock o no hay usuario
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}