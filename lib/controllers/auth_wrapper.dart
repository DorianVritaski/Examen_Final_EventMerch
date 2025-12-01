import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_movil_1/controllers/auth_controller.dart';
import 'package:app_movil_1/views/home_screen.dart';
import 'package:app_movil_1/views/login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthController().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final User? user = snapshot.data;
          return user == null ? const LoginScreen() : const HomeScreen();
        }
        // Muestra un indicador de carga mientras se verifica el estado de auth
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

