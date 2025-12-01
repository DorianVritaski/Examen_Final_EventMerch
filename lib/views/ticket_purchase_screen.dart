import 'package:flutter/material.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/controllers/ticket_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TicketPurchaseScreen extends StatefulWidget {
  final EventModel event;
  const TicketPurchaseScreen({super.key, required this.event});

  @override
  State<TicketPurchaseScreen> createState() => _TicketPurchaseScreenState();
}

class _TicketPurchaseScreenState extends State<TicketPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final TicketController _ticketController = TicketController();
  bool _isProcessing = false;

  void _submitPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isProcessing = true);

      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Usuario no autenticado.')),
        );
        setState(() => _isProcessing = false);
        return;
      }

      // Simular un retraso de pago
      await Future.delayed(const Duration(seconds: 2));

      final error = await _ticketController.purchaseTicket(userId, widget.event);

      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Compra exitosa!'), backgroundColor: Colors.green),
          );
          // Volver dos pantallas atrás (a la lista de eventos)
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error en la compra: $error')),
          );
        }
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Compra'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('Estás comprando una entrada para:', style: Theme.of(context).textTheme.titleMedium),
              Text(widget.event.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Precio: \$${widget.event.ticketPrice.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge),
              const Divider(height: 32),
              Text('Datos de la Tarjeta (Simulación)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Número de Tarjeta', prefixIcon: Icon(Icons.credit_card)),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(labelText: 'MM/AA'),
                      keyboardType: TextInputType.datetime,
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(labelText: 'CVV'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nombre del Titular'),
                validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                onPressed: _isProcessing ? null : _submitPayment,
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('Pagar \$${widget.event.ticketPrice.toStringAsFixed(2)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}