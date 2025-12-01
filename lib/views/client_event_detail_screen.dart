import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/views/event_products_for_client_screen.dart';
import 'package:app_movil_1/views/ticket_purchase_screen.dart';

class ClientEventDetailScreen extends StatelessWidget {
  final EventModel event;

  const ClientEventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Cabecera con detalles del evento ---
            _buildEventHeader(context),
            
            // --- Botones de Acción ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.confirmation_number_outlined),
                    label: Text('Comprar Entrada (\$${event.ticketPrice.toStringAsFixed(2)})'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => TicketPurchaseScreen(event: event),
                      ));
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Ver Merchandising'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                      side: BorderSide(color: Theme.of(context).colorScheme.primary),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => EventProductsForClientScreen(event: event),
                      ));
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para mostrar la cabecera con los detalles del evento
  Widget _buildEventHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 200,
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
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.grey, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(event.location, style: Theme.of(context).textTheme.bodyLarge)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat.yMMMMEEEEd('es_ES').format(event.date.toDate()),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}