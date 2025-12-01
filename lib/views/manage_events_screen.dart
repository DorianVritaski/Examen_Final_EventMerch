import 'package:app_movil_1/controllers/admin_controller.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app_movil_1/views/manage_event_products_screen.dart';
import 'package:app_movil_1/views/edit_event_screen.dart';

class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  final AdminController _adminController = AdminController();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: _adminController.getEventsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay eventos. ¡Añade uno nuevo!'),
            );
          }

          final events = snapshot.data!.docs.map((doc) {
            return EventModel.fromFirestore(doc);
          }).toList();

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
                clipBehavior: Clip.antiAlias, // Recorta el contenido (la imagen) a los bordes redondeados de la tarjeta.
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Contenedor de la imagen
                    SizedBox(
                      height: 180, // Altura fija para la imagen
                      width: double.infinity,
                      child: event.imageUrl.isNotEmpty
                          ? Image.network(
                              event.imageUrl,
                              fit: BoxFit.cover, // La imagen cubre todo el espacio
                              errorBuilder: (context, error, stackTrace) {
                                // Widget que se muestra si la imagen no carga
                                return const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey));
                              },
                            )
                          : Container( // Placeholder si no hay imagen
                              color: Colors.grey[200],
                              child: const Center(child: Icon(Icons.event, size: 50, color: Colors.grey)),
                            ),
                    ),
                    // ListTile para los detalles y acciones
                    ListTile(
                      title: Text(event.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Text('${event.location}\n${DateFormat.yMMMd('es_ES').format(event.date.toDate())}'),
                      isThreeLine: true, // Permite más espacio para el subtítulo
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => ManageEventProductsScreen(event: event),
                        ));
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Editar evento',
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => EditEventScreen(event: event),
                              ));
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_forever),
                            color: Colors.red[700],
                            tooltip: 'Eliminar evento',
                            onPressed: () => _showDeleteConfirmationDialog(context, event),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
  }

  void _showDeleteConfirmationDialog(BuildContext context, EventModel event) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que quieres eliminar permanentemente el evento "${event.name}" y todos sus productos asociados? Esta acción no se puede deshacer.'),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            TextButton(
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(ctx).pop(); // Cierra el diálogo
                final error = await _adminController.deleteEvent(event.id);
                if (mounted) {
                  if (error == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Evento eliminado con éxito')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al eliminar: $error')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}
