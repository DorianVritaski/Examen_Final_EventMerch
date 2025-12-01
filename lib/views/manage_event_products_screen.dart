import 'package:app_movil_1/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:app_movil_1/views/add_product_screen.dart';

class ManageEventProductsScreen extends StatefulWidget {
  final EventModel event;

  const ManageEventProductsScreen({super.key, required this.event});

  @override
  State<ManageEventProductsScreen> createState() => _ManageEventProductsScreenState();
}

class _ManageEventProductsScreenState extends State<ManageEventProductsScreen> {
  final AdminController _adminController = AdminController();

  // Widget para mostrar la cabecera con los detalles del evento
  Widget _buildEventHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Imagen del evento
        SizedBox(
          height: 200,
          width: double.infinity,
          child: widget.event.imageUrl.isNotEmpty
              ? Image.network(
                  widget.event.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey));
                  },
                )
              : Container(
                  color: Colors.grey[200],
                  child: const Center(child: Icon(Icons.event, size: 50, color: Colors.grey)),
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      widget.event.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(widget.event.eventCode, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.grey, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(widget.event.location, style: Theme.of(context).textTheme.bodyLarge)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat.yMMMMEEEEd('es_ES').format(widget.event.date.toDate()),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.sell_outlined, color: Colors.grey, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Precio de entrada: \$${widget.event.ticketPrice.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Productos: ${widget.event.name}',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildEventHeader(),
            const Divider(thickness: 2),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Variantes de Producto del Evento',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            // StreamBuilder para la lista de productos
            StreamBuilder<QuerySnapshot>(
              stream: _adminController.getProductVariantsForEventStream(widget.event.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final productVariants = snapshot.data?.docs.map((doc) {
                  return ProductModel.fromFirestore(doc);
                }).toList() ?? [];

                if (productVariants.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0),
                    child: Center(
                      child: Text('Este evento aún no tiene productos asignados. Presiona (+) para añadir el primero.', textAlign: TextAlign.center),
                    ),
                  );
                }

                // Usamos un Column en lugar de ListView.builder para evitar problemas de scroll anidado.
                return Column(
                  children: productVariants.map((variant) => _buildProductVariantTile(variant)).toList(),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navega a la pantalla de añadir producto, pasando el evento actual
          // para que pueda ser pre-seleccionado.
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => const AddProductScreen(), // Aquí podrías pasar el evento si modificas AddProductScreen
          ));
        },
        child: const Icon(Icons.add),
        tooltip: 'Añadir nueva variante de producto',
      ),
    );
  }

  Widget _buildProductVariantTile(ProductModel variant) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(variant.imageUrl),
          onBackgroundImageError: (_, __) {},
        ),
        title: Text(variant.name),
        subtitle: Text('SKU: ${variant.sku}\nStock: ${variant.stock}'),
        isThreeLine: true,
        trailing: const Icon(Icons.edit),
        onTap: () {
          // TODO: Implementar diálogo para editar el stock de esta variante.
        },
      ),
    );
  }
}
          