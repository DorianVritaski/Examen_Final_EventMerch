import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/views/client_event_detail_screen.dart';

class ClientEventsScreen extends StatefulWidget {
  const ClientEventsScreen({super.key});

  @override
  State<ClientEventsScreen> createState() => _ClientEventsScreenState();
}

class _ClientEventsScreenState extends State<ClientEventsScreen> {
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
            child: Text('No hay eventos disponibles en este momento.'),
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
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ClientEventDetailScreen(event: event),
                  ));
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 180,
                      width: double.infinity,
                      child: event.imageUrl.isNotEmpty
                          ? Image.network(
                              event.imageUrl,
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
                    ListTile(
                      title: Text(event.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Text('${event.location}\n${DateFormat.yMMMd('es_ES').format(event.date.toDate())}'),
                      isThreeLine: true,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}