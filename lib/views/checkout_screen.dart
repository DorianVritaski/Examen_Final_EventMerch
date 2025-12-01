import 'package:flutter/material.dart';
import 'package:app_movil_1/models/cart_item_model.dart';
import 'package:app_movil_1/views/product_payment_screen.dart';

enum DeliveryMethod { pickup, delivery }

class CheckoutScreen extends StatefulWidget {
  final List<CartItemModel> cartItems;
  final double subtotal;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.subtotal,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DeliveryMethod _selectedMethod = DeliveryMethod.pickup;
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _proceedToPayment() {
    if (_selectedMethod == DeliveryMethod.delivery) {
      if (!_formKey.currentState!.validate()) {
        return; // Si es envío a domicilio, valida la dirección
      }
    }

    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => ProductPaymentScreen(
        cartItems: widget.cartItems,
        subtotal: widget.subtotal,
        deliveryMethod: _selectedMethod,
        address: _selectedMethod == DeliveryMethod.delivery ? _addressController.text : null,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Método de Entrega'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Selecciona una opción:', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            RadioListTile<DeliveryMethod>(
              title: const Text('Recojo en el evento'),
              subtitle: const Text('Recoge tus productos directamente en el evento sin costo adicional.'),
              value: DeliveryMethod.pickup,
              groupValue: _selectedMethod,
              onChanged: (value) => setState(() => _selectedMethod = value!),
            ),
            RadioListTile<DeliveryMethod>(
              title: const Text('Envío a domicilio'),
              subtitle: const Text('Recibe tus productos en la puerta de tu casa (costo adicional podría aplicar).'),
              value: DeliveryMethod.delivery,
              groupValue: _selectedMethod,
              onChanged: (value) => setState(() => _selectedMethod = value!),
            ),
            if (_selectedMethod == DeliveryMethod.delivery)
              Padding(
                padding: const EdgeInsets.only(top: 16.0, left: 16, right: 16),
                child: Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Dirección de envío',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value!.isEmpty ? 'La dirección es requerida para el envío' : null,
                  ),
                ),
              ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              onPressed: _proceedToPayment,
              child: const Text('Continuar al Pago'),
            ),
          ],
        ),
      ),
    );
  }
}