import 'package:flutter/material.dart';
import 'package:app_movil_1/controllers/product_controller.dart';
import 'package:app_movil_1/models/product_model.dart';
import 'package:app_movil_1/models/event_model.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';

class EditProductScreen extends StatefulWidget {
  final ProductModel product;
  const EditProductScreen({super.key, required this.product});

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _imageUrlController;
  late TextEditingController _stockController;

  final ProductController _productController = ProductController();
  final AdminController _adminController = AdminController();

  // Variables para los desplegables y el SKU
  EventModel? _selectedEvent;
  List<EventModel> _eventsList = []; // Para almacenar la lista de eventos
  String? _selectedCategory;
  String? _selectedColorKey;
  String? _selectedSize;
  String _generatedSku = "";
  bool _isSizeSelectionEnabled = true;

  // Opciones para los desplegables
  final List<String> _categories = ['POLO', 'TAZA', 'GORRA', 'POSTER'];
  final Map<String, String> _colors = {'Rojo': 'RED', 'Azul': 'BLU', 'Verde': 'GRN', 'Blanco': 'WHT', 'Negro': 'BLK'};
  final List<String> _sizes = ['S', 'M', 'L', 'XL', 'STD'];
  final List<String> _sizelessCategories = ['TAZA', 'GORRA', 'POSTER'];

  @override
  void initState() {
    super.initState();
    // Inicializar controladores con los datos del producto existente
    _nameController = TextEditingController(text: widget.product.name);
    _descriptionController = TextEditingController(text: widget.product.description);
    _priceController = TextEditingController(text: widget.product.price.toString());
    _imageUrlController = TextEditingController(text: widget.product.imageUrl);
    _stockController = TextEditingController(text: widget.product.stock.toString());

    // Inicializar desplegables
    _selectedCategory = widget.product.category;
    _selectedSize = widget.product.size;
    _generatedSku = widget.product.sku;

    // Encontrar la clave del color a partir de su valor
    _selectedColorKey = _colors.entries.firstWhere((entry) => entry.value == widget.product.color, orElse: () => _colors.entries.first).key;

    // Cargar el evento correspondiente
    _loadInitialData();

    // Determinar si la selección de talla debe estar habilitada inicialmente
    _isSizeSelectionEnabled = !_sizelessCategories.contains(widget.product.category);
  }

  Future<void> _loadInitialData() async {
    final events = await _adminController.getEventsList();
    setState(() {
      _eventsList = events;
      try {
        _selectedEvent = events.firstWhere((e) => e.id == widget.product.eventId);
      } catch (e) {
        _selectedEvent = null; // El evento original ya no existe
      }
    });
  }

  void _updateSku() {
    setState(() {
      final eventCode = _selectedEvent?.eventCode ?? '';
      final category = _selectedCategory ?? '';
      final size = _selectedSize ?? '';
      final colorCode = _selectedColorKey != null ? _colors[_selectedColorKey] : '';

      if (eventCode.isNotEmpty && category.isNotEmpty && size.isNotEmpty && colorCode!.isNotEmpty) {
        _generatedSku = '$eventCode-$category-$size-$colorCode';
      } else {
        _generatedSku = "Complete los campos para generar el SKU";
      }
    });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final updatedProduct = ProductModel(
        id: widget.product.id, // Mantener el ID original
        name: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        imageUrl: _imageUrlController.text,
        stock: int.parse(_stockController.text),
        eventId: _selectedEvent!.id,
        category: _selectedCategory!,
        color: _colors[_selectedColorKey]!,
        size: _selectedSize!,
        sku: _generatedSku,
      );

      final error = await _productController.updateProduct(updatedProduct);

      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Producto actualizado con éxito')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // --- Selección de Evento ---
              DropdownButtonFormField<EventModel>(
                value: _selectedEvent,
                hint: const Text('Seleccione un Evento'),
                items: _eventsList.map((event) {
                  return DropdownMenuItem(value: event, child: Text(event.name));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedEvent = value;
                    _updateSku();
                  });
                },
                validator: (value) => value == null ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),

              // --- Campos de texto ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                hint: const Text('Seleccione una Categoría'),
                items: _categories.map((category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                    if (value != null && _sizelessCategories.contains(value)) {
                      _isSizeSelectionEnabled = false;
                      _selectedSize = 'STD';
                    } else {
                      _isSizeSelectionEnabled = true;
                      if (_selectedSize == 'STD') _selectedSize = null;
                    }
                    _updateSku();
                  });
                },
                validator: (value) => value == null ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedColorKey,
                hint: const Text('Seleccione un Color'),
                items: _colors.keys.map((colorName) {
                  return DropdownMenuItem(value: colorName, child: Text(colorName));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedColorKey = value;
                    _updateSku();
                  });
                },
                validator: (value) => value == null ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedSize,
                hint: const Text('Seleccione una Talla'),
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
                    : null,
                validator: (value) => value == null ? 'Campo requerido' : null,
                decoration: InputDecoration(
                  filled: !_isSizeSelectionEnabled,
                  fillColor: Colors.grey[200],
                ),
              ),
              const SizedBox(height: 12),

              // --- Campos de texto restantes ---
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
                keyboardType: TextInputType.url,
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Requerido';
                  if (int.tryParse(value) == null) return 'Número inválido';
                  return null;
                },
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
                    const Text('SKU:', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(_generatedSku, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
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
