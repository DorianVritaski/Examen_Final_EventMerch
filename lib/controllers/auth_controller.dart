import 'package:app_movil_1/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para escuchar los cambios de estado de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Obtener el usuario actual
  User? get currentUser => _auth.currentUser;

  // Iniciar sesión con correo y contraseña
  Future<String?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Éxito
    } on FirebaseAuthException catch (e) {
      return e.message; // Devuelve el mensaje de error
    }
  }

  // Registrar un nuevo usuario
  Future<String?> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? adminCode,
  }) async {
    try {
      // 1. Crear el usuario en Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;

      if (user != null) {
        // 2. Determinar el rol del usuario
        String role = (adminCode == 'ADMIN123') ? 'admin' : 'user';

        // 3. Crear el modelo de usuario
        UserModel newUser =
            UserModel(uid: user.uid, email: user.email!, role: role);

        // 4. Guardar el usuario en la colección 'users' de Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(newUser.toJson());
      }

      return null; // Éxito
    } on FirebaseAuthException catch (e) {
      return e.message; // Devuelve el mensaje de error
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Obtener el modelo de usuario desde Firestore
  Future<UserModel?> getUserModel() async {
    User? currentUser = _auth.currentUser;
    if (currentUser != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
        if (doc.exists) {
          return UserModel.fromJson(doc.data() as Map<String, dynamic>);
        }
      } catch (e) {
        // Considera manejar este error de una forma más visible para el usuario
        print("Error al obtener datos del usuario: $e");
        return null;
      }
    }
    return null;
  }
}