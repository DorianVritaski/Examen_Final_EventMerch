import 'package:flutter/material.dart';
import 'package:app_movil_1/controllers/auth_controller.dart';
import 'package:app_movil_1/main.dart'; // Para acceder a MainApp.of(context)
import 'package:app_movil_1/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_movil_1/views/add_product_screen.dart';
import 'package:app_movil_1/views/add_event_screen.dart';
import 'package:app_movil_1/views/manage_events_screen.dart';
import 'package:app_movil_1/controllers/product_controller.dart';
import 'package:app_movil_1/models/product_model.dart';
import 'package:app_movil_1/controllers/admin_controller.dart';
import 'package:app_movil_1/views/product_detail_screen.dart';
import 'package:app_movil_1/views/edit_product_screen.dart';
import 'package:app_movil_1/views/client_events_screen.dart';
import 'package:app_movil_1/views/client_event_detail_screen.dart';
import 'package:app_movil_1/controllers/cart_controller.dart';
import 'package:app_movil_1/models/cart_item_model.dart';
import 'package:app_movil_1/models/order_model.dart';
import 'package:app_movil_1/controllers/ticket_controller.dart';
import 'package:intl/intl.dart';
import 'package:app_movil_1/views/checkout_screen.dart';
import 'package:app_movil_1/controllers/order_controller.dart';

// Widgets de pantalla de marcador de posición para la tienda
class ProductosScreen extends StatelessWidget {
  final bool isAdmin;
  const ProductosScreen({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final ProductController productController = ProductController();
    final AdminController adminController = AdminController();
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: productController.getProductsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay productos disponibles en este momento.'),
            );
          }

          final products = snapshot.data!.docs.map((doc) {
            return ProductModel.fromFirestore(doc);
          }).toList();

          // Usamos un FutureBuilder anidado para obtener los nombres de los eventos
          return FutureBuilder(
            future: adminController.getEventsList(),
            builder: (context, eventSnapshot) {
              if (!eventSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              // Creamos un mapa de ID de evento a nombre de evento para una búsqueda rápida
              final eventMap = {for (var event in eventSnapshot.data!) event.id: event.name};

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Dos columnas
                  crossAxisSpacing: 12, // Espacio horizontal
                  mainAxisSpacing: 12, // Espacio vertical
                  childAspectRatio: 2 / 3, // Proporción para tarjetas más altas que anchas
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  final eventName = eventMap[product.eventId] ?? 'Evento Desconocido';

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Contenedor de la imagen con el menú superpuesto
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                product.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(child: Icon(Icons.broken_image, color: Colors.grey));
                                },
                              ),
                              if (isAdmin)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: IconButton(
                                    icon: const Icon(Icons.more_vert, color: Colors.white),
                                    onPressed: () => _showAdminOptions(context, product, eventName),
                                    splashRadius: 20,
                                    style: IconButton.styleFrom(backgroundColor: Colors.black.withOpacity(0.3)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Detalles del producto
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(eventName, style: TextStyle(fontSize: 12, color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                                  Text('Stock: ${product.stock}', style: const TextStyle(fontSize: 12)),
                                ],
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
        },
      ),
      floatingActionButton: currentUser == null
          ? null
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.exists) {
                  final userData = snapshot.data!.data() as Map<String, dynamic>;
                  if (userData['role'] == 'admin') {
                    return FloatingActionButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const AddProductScreen()),
                        );
                      },
                      child: const Icon(Icons.add),
                    );
                  }
                }
                // Si no es admin, o mientras carga, no muestra nada.
                return const SizedBox.shrink();
              },
            ),
    );
  }

  void _showAdminOptions(BuildContext context, ProductModel product, String eventName) {
    final productController = ProductController();
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Más detalles'),
              onTap: () {
                Navigator.of(ctx).pop(); // Cierra el bottom sheet
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(product: product, eventName: eventName),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Editar'),
              onTap: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => EditProductScreen(product: product),
                ));
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_forever, color: Colors.red[700]),
              title: Text('Eliminar', style: TextStyle(color: Colors.red[700])),
              onTap: () {
                Navigator.of(ctx).pop();
                _showDeleteConfirmation(context, product, productController);
              },
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, ProductModel product, ProductController controller) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que quieres eliminar permanentemente el producto "${product.name}" con SKU: ${product.sku}? Esta acción no se puede deshacer.'),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            TextButton(
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(ctx).pop(); // Cierra el diálogo de confirmación
                final error = await controller.deleteProduct(product.id);
                if (context.mounted) {
                  if (error == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Producto eliminado con éxito')),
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

class CarritoScreen extends StatelessWidget {
  const CarritoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final CartController cartController = CartController();
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return const Center(child: Text('Inicia sesión para ver tu carrito.'));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: cartController.getCartStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.remove_shopping_cart_outlined, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Tu carrito está vacío', style: TextStyle(fontSize: 18)),
              ],
            ),
          );
        }

        final cartItems = snapshot.data!.docs.map((doc) => CartItemModel.fromFirestore(doc)).toList();
        double subtotal = cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: SizedBox(
                        width: 50,
                        height: 50,
                        child: Image.network(item.imageUrl, fit: BoxFit.cover),
                      ),
                      title: Text(item.name),
                      subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () {
                              cartController.updateCartItemQuantity(userId, item.productId, item.quantity - 1);
                            },
                          ),
                          Text(item.quantity.toString(), style: const TextStyle(fontSize: 16)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              // Aquí también deberíamos verificar el stock y el límite de 3
                              // Por simplicidad, lo dejamos así, pero la lógica del controlador ya lo previene.
                              cartController.updateCartItemQuantity(userId, item.productId, item.quantity + 1);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Resumen y botón de pago
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('\$${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => CheckoutScreen(
                          cartItems: cartItems,
                          subtotal: subtotal,
                        ),
                      ));
                    },
                    child: const Text('Proceder al Pago'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class PerfilScreen extends StatelessWidget {
  final UserModel user;
  final AuthController _authController = AuthController();

  PerfilScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return _buildProfileView(context);
  }

  Widget _buildProfileView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Bienvenido, ${user.email}', style: Theme.of(context).textTheme.titleLarge),
            Text('Rol: ${user.role}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 30),

            // --- Panel de Administración (solo visible para admins) ---
            if (user.role == 'admin')
              _buildAdminPanel(context),

            // --- Panel de Usuario (solo visible para clientes) ---
            if (user.role == 'user')
              _buildUserPanel(context, user.uid),

            const Spacer(), // Ocupa el espacio disponible para empujar el botón de logout hacia abajo

            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () async {
                await _authController.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminPanel(BuildContext context) {
    return Column(
      children: [
        const Text('Panel de Administración', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ListTile(
          leading: const Icon(Icons.add_shopping_cart),
          title: const Text('Añadir Variante de Producto'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddProductScreen())),
        ),
        ListTile(
          leading: const Icon(Icons.event),
          title: const Text('Añadir Nuevo Evento'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddEventScreen())),
        ),
        const Divider(height: 40),
      ],
    );
  }

  Widget _buildUserPanel(BuildContext context, String userId) {
    final TicketController ticketController = TicketController();
    final OrderController orderController = OrderController();
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mis Tickets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            flex: 1,
            child: StreamBuilder<QuerySnapshot>(
              stream: ticketController.getTicketsStream(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('Aún no has comprado tickets.'));
                final tickets = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final ticketData = tickets[index].data() as Map<String, dynamic>;
                    final purchaseDate = (ticketData['purchaseDate'] as Timestamp).toDate();
                    return Card(child: ListTile(leading: const Icon(Icons.confirmation_number, color: Colors.deepPurple), title: Text(ticketData['eventName'], style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('Comprado el: ${DateFormat.yMd('es_ES').add_jm().format(purchaseDate)}'), trailing: Text('\$${(ticketData['price'] as double).toStringAsFixed(2)}')));
                  },
                );
              },
            ),
          ),
          const Divider(height: 24),
          const Text('Mis Pedidos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            flex: 2,
            child: StreamBuilder<QuerySnapshot>(
              stream: orderController.getOrdersStream(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('Aún no has realizado pedidos.'));
                final orders = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final orderData = orders[index].data() as Map<String, dynamic>;
                    final orderDate = (orderData['orderDate'] as Timestamp).toDate();
                    return Card(child: ListTile(leading: const Icon(Icons.shopping_bag, color: Colors.deepPurple), title: Text('Pedido del ${DateFormat.yMd('es_ES').format(orderDate)}'), subtitle: Text('Total: \$${(orderData['total'] as double).toStringAsFixed(2)}\nEstado: ${orderData['status']}'), isThreeLine: true, trailing: const Icon(Icons.arrow_forward_ios)));
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
    
}


// HomeScreen es el widget que contiene la barra de navegación inferior.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthController _authController = AuthController();
  UserModel? _currentUser;
  bool _isLoading = true;

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    _currentUser = await _authController.getUserModel();
    setState(() => _isLoading = false);
  }

  void onItemTapped(int item) {
    setState(() {
      _selectedIndex = item;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> titulos = [
      'Productos',
      'Carrito', // Título por defecto
      'Perfil de Usuario',
    ];

    // Si está cargando, muestra un spinner
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Define las pantallas y los items de la barra de navegación según el rol
    List<Widget> pantallas = [];
    List<BottomNavigationBarItem> navItems = [];

    bool isAdmin = _currentUser?.role == 'admin';

    // Pantalla 1: Productos (común para ambos)
    if (isAdmin) {
      pantallas.add(ProductosScreen(isAdmin: true));
      titulos[0] = 'Gestión de Productos';
    } else {
      pantallas.add(const ClientEventsScreen());
      titulos[0] = 'Eventos';
    }
    navItems.add(BottomNavigationBarItem(icon: Icon(isAdmin ? Icons.store : Icons.event), label: isAdmin ? 'Productos' : 'Eventos'));
    titulos[1] = isAdmin ? 'Gestión Eventos' : 'Carrito';

    // Pantalla 2: Carrito (user) o Gestionar Eventos (admin)
    if (isAdmin) {
      pantallas.add(const ManageEventsScreen());
      navItems.add(const BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Gestión Eventos'));
    } else {
      pantallas.add(const CarritoScreen());
      navItems.add(const BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Carrito'));
    }

    // Pantalla 3: Perfil (común para ambos)
    pantallas.add(PerfilScreen(user: _currentUser!));
    navItems.add(const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'));

    // Ajusta el índice seleccionado si es necesario para evitar errores de rango
    if (_selectedIndex >= pantallas.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(titulos[_selectedIndex]),
        actions: [
          IconButton(
            icon: Icon(MainApp.of(context)?.themeMode == ThemeMode.light
                ? Icons.dark_mode
                : Icons.light_mode),
            onPressed: () {
              final newTheme = MainApp.of(context)?.themeMode == ThemeMode.light
                  ? ThemeMode.dark
                  : ThemeMode.light;
              MainApp.of(context)?.changeTheme(newTheme);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'about') {
                showAboutDialog(
                  context: context,
                  applicationName: 'Tienda Online',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(Icons.store),
                  children: [const Text("Aplicación de tienda para explorar productos.")],
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'about', child: Text('Acerca de')),
            ],
          ),
        ],
      ),
      body: pantallas[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: navItems,
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: onItemTapped,
      ),
    );
  }
}
