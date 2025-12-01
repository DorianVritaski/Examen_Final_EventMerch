import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app_movil_1/controllers/auth_wrapper.dart';
import 'package:app_movil_1/views/home_screen.dart';
import 'package:app_movil_1/views/login_screen.dart';
import 'package:app_movil_1/views/registration_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

// El punto de entrada principal de la aplicación.
void main() async {
  // Asegura que los bindings de Flutter estén inicializados antes de cualquier otra cosa.
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializa Firebase para que la app pueda usar sus servicios.
  await Firebase.initializeApp();
  // Inicializa los datos de localización para el formato de fechas en español.
  await initializeDateFormatting('es_ES', null);
  // Ejecuta la aplicación principal.
  runApp(MainApp());
}

// MainApp es el widget raíz de la aplicación.
class MainApp extends StatefulWidget {
  MainApp({super.key});

  // Este método estático permite que los widgets hijos (como BottomNav)
  // encuentren y llamen a los métodos de _MainAppState, como changeTheme.
  static _MainAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MainAppState>();

  @override
  State<MainApp> createState() => _MainAppState();
}

// El estado de MainApp. Contiene la lógica para cambiar el tema.
class _MainAppState extends State<MainApp> {
  // Almacena el modo de tema actual. Por defecto, es claro.
  ThemeMode _themeMode = ThemeMode.light;

  // Getter público para que otros widgets puedan leer el modo de tema actual.
  ThemeMode get themeMode => _themeMode;

  // Método para cambiar el tema. Llama a setState para reconstruir la UI con el nuevo tema.
  void changeTheme(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // MaterialApp es el widget que configura la aplicación a nivel raíz.
    return MaterialApp(
      title: "Tienda App",
      // Define el tema para el modo claro.
      theme: ThemeData(primarySwatch: Colors.deepPurple, brightness: Brightness.light),
      // Define el tema para el modo oscuro.
      darkTheme: ThemeData(brightness: Brightness.dark, primarySwatch: Colors.deepPurple),
      // Le dice a MaterialApp qué tema usar basado en la variable _themeMode.
      themeMode: _themeMode,
      // La pantalla inicial se gestiona con AuthWrapper.
      home: const AuthWrapper(),
      // Definimos las rutas para la navegación nombrada.
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegistrationScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
