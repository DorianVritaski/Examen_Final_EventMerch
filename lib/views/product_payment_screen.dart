import 'package:flutter/material.dart';
import 'package:app_movil_1/models/cart_item_model.dart';
import 'package:app_movil_1/controllers/order_controller.dart';
import 'package:app_movil_1/views/checkout_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductPaymentScreen extends StatefulWidget {
  final List<CartItemModel> cartItems;
  final double subtotal;
  final DeliveryMethod deliveryMethod;
  final String? address;

  const ProductPaymentScreen({
    super.key,
    required this.cartItems,
    required this.subtotal,
    required this.deliveryMethod,
    this.address,
  });

  @override
  State<ProductPaymentScreen> createState() => _ProductPaymentScreenState();
}

class _ProductPaymentScreenState extends State<ProductPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final OrderController _orderController = OrderController();
  bool _isProcessing = false;

  void _submitPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isProcessing = true);

      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Usuario no autenticado.')));
        setState(() => _isProcessing = false);
        return;
      }

      await Future.delayed(const Duration(seconds: 2)); // Simular pago

      final error = await _orderController.createOrder(
        userId: userId,
        items: widget.cartItems,
        total: widget.subtotal,
        deliveryMethod: widget.deliveryMethod == DeliveryMethod.pickup ? 'Recojo en evento' : 'Envío a domicilio',
        address: widget.address,
      );

      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Pedido realizado con éxito!'), backgroundColor: Colors.green),
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al procesar el pedido: $error')));
        }
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Realizar Pago')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('Total a Pagar:', style: Theme.of(context).textTheme.titleMedium),
              Text('\$${widget.subtotal.toStringAsFixed(2)}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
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
                  Expanded(child: TextFormField(decoration: const InputDecoration(labelText: 'MM/AA'), keyboardType: TextInputType.datetime, validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(decoration: const InputDecoration(labelText: 'CVV'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null)),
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
                    : Text('Pagar \$${widget.subtotal.toStringAsFixed(2)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}