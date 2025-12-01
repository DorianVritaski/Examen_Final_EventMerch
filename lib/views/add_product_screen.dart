import 'package:flutter/material.dart';
import 'package:app_movil_1/controllers/product_controller.dart';
import 'package:app_movil_1/models/product_model.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final ProductController _productController = ProductController();
  final _stockController = TextEditingController();
  final AdminController _adminController = AdminController();


  // Variables para los desplegables y el SKU
  EventModel? _selectedEvent;
  String? _selectedCategory;
  String? _selectedColor;
  String? _selectedSize;
  String _generatedSku = "SKU se generará aquí";
  bool _isSizeSelectionEnabled = true; // Controla si el dropdown de talla está habilitado

  // Opciones para los desplegables
  final List<String> _categories = ['POLO', 'TAZA', 'GORRA', 'POSTER'];
  final Map<String, String> _colors = {'Rojo': 'RED', 'Azul': 'BLU', 'Verde': 'GRN', 'Blanco': 'WHT', 'Negro': 'BLK'};
  final List<String> _sizes = ['S', 'M', 'L', 'XL', 'STD']; // STD para Standard (tazas, posters)
  final List<String> _sizelessCategories = ['TAZA', 'GORRA', 'POSTER'];

  @override
  void initState() {
    super.initState();
    // Añadimos listeners para actualizar el SKU automáticamente
    _nameController.addListener(_updateSku);
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateSku);
    _nameController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _updateSku() {
    setState(() {
      final eventCode = _selectedEvent?.eventCode ?? '';
      final category = _selectedCategory ?? '';
      final size = _selectedSize ?? '';
      final color = _selectedColor != null ? _colors.entries.firstWhere((e) => e.key == _selectedColor).value : '';
      
      // Solo genera el SKU si todos los campos están seleccionados
      if (eventCode.isNotEmpty && category.isNotEmpty && size.isNotEmpty && color.isNotEmpty) {
        _generatedSku = '$eventCode-$category-$size-$color';
      } else {
        _generatedSku = "Complete los campos para generar el SKU";
      }
    });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {

      final newProduct = ProductModel(
        id: '', // Firestore generará el ID
        name: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        imageUrl: _imageUrlController.text,
        eventId: _selectedEvent!.id,
        category: _selectedCategory!,
        color: _colors[_selectedColor]!,
        size: _selectedSize!,
        stock: int.parse(_stockController.text),
        sku: _generatedSku,
      );
      final error = await _productController.addProduct(newProduct);

      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Variante de producto añadida con éxito')),
          );
          Navigator.of(context).pop(); // Vuelve a la pantalla anterior
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $error')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Añadir Nuevo Producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              // --- Selección de Evento ---
              FutureBuilder<List<EventModel>>(
                future: _adminController.getEventsList(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final events = snapshot.data!;
                  return DropdownButtonFormField<EventModel>(
                    value: _selectedEvent,
                    hint: const Text('Seleccione un Evento'),
                    items: events.map((event) {
                      return DropdownMenuItem(value: event, child: Text(event.name));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedEvent = value;
                        _updateSku();
                      });
                    },
                    validator: (value) => value == null ? 'Campo requerido' : null,
                  );
                },
              ),
              const SizedBox(height: 12),

              // --- Campos de texto ---

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Precio'),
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
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),

              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(labelText: 'Stock Inicial'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Requerido';
                  if (int.tryParse(value) == null) return 'Número inválido';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Desplegables para SKU ---
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                hint: const Text('Seleccione una Categoría'),
                items: _categories.map((category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                    // Lógica para habilitar/deshabilitar la selección de talla
                    if (value != null && _sizelessCategories.contains(value)) {
                      _isSizeSelectionEnabled = false;
                      _selectedSize = 'STD'; // Asigna automáticamente la talla estándar
                    } else {
                      _isSizeSelectionEnabled = true;
                      // Si cambiamos a una categoría con tallas, limpiamos la selección anterior
                      if (_selectedSize == 'STD') {
                        _selectedSize = null;
                      }
                    }
                    _updateSku();
                  });
                },
                validator: (value) => value == null ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedColor,
                hint: const Text('Seleccione un Color'),
                items: _colors.keys.map((colorName) {
                  return DropdownMenuItem(value: colorName, child: Text(colorName));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedColor = value;
                    _updateSku();
                  });
                },
                validator: (value) => value == null ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedSize,
                hint: const Text('Seleccione una Talla'),
                // Filtramos las tallas si la selección no está habilitada
                items: (_isSizeSelectionEnabled ? _sizes.where((s) => s != 'STD') : _sizes.where((s) => s == 'STD'))
                    .map((size) => DropdownMenuItem(value: size, child: Text(size)))
                    .toList(),
                onChanged: _isSizeSelectionEnabled
                    ? (value) {
                        setState(() {
                          _selectedSize = value;
                          _updateSku();
                        });
                      }
                    : null, // Deshabilita el onChanged si no se puede seleccionar
                validator: (value) => value == null ? 'Campo requerido' : null,
                // Estilo visual para cuando está deshabilitado
                decoration: InputDecoration(
                  filled: !_isSizeSelectionEnabled,
                  fillColor: Colors.grey[200],
                ),
              ),
              const SizedBox(height: 20),

              // --- Visualización del SKU ---
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SKU Generado:', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(
                      _generatedSku,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Añadir Variante de Producto'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
