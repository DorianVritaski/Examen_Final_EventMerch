import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';
import 'package:intl/intl.dart';

class EditEventScreen extends StatefulWidget {
  final EventModel event;
  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _ticketPriceController;
  late TextEditingController _imageUrlController;
  late TextEditingController _eventCodeController;
  DateTime? _selectedDate;

  final AdminController _adminController = AdminController();

  @override
  void initState() {
    super.initState();
    // Inicializamos los controladores con los datos del evento existente
    _nameController = TextEditingController(text: widget.event.name);
    _locationController = TextEditingController(text: widget.event.location);
    _ticketPriceController = TextEditingController(text: widget.event.ticketPrice.toString());
    _imageUrlController = TextEditingController(text: widget.event.imageUrl);
    _eventCodeController = TextEditingController(text: widget.event.eventCode);
    _selectedDate = widget.event.date.toDate();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, seleccione una fecha para el evento')),
        );
        return;
      }

      // Creamos un nuevo modelo con los datos actualizados, pero manteniendo el ID original
      final updatedEvent = EventModel(
        id: widget.event.id,
        name: _nameController.text,
        location: _locationController.text,
        date: Timestamp.fromDate(_selectedDate!),
        ticketPrice: double.parse(_ticketPriceController.text),
        imageUrl: _imageUrlController.text,
        eventCode: _eventCodeController.text,
      );

      final error = await _adminController.updateEvent(updatedEvent);

      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Evento actualizado con éxito')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $error')),
          );
        }
      }
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Evento'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Evento'),
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _eventCodeController,
                decoration: const InputDecoration(labelText: 'Código del Evento'),
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Ubicación'),
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _ticketPriceController,
                decoration: const InputDecoration(labelText: 'Precio de Entrada'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Campo requerido';
                  if (double.tryParse(value) == null) return 'Ingrese un número válido';
                  return null;
                },
              ),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'URL de la Imagen'),
                keyboardType: TextInputType.url,
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDate == null
                          ? 'No se ha seleccionado fecha'
                          : 'Fecha: ${DateFormat.yMd().format(_selectedDate!)}',
                    ),
                  ),
                  TextButton(onPressed: _pickDate, child: const Text('Seleccionar Fecha')),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Guardar Cambios'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
