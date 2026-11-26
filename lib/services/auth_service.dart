
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Escuchar cambios de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuario actual
  User? get currentUser => _auth.currentUser;

  // Comprobar si es un usuario registrado
  bool get esUsuarioRegistrado {
    final usuario = _auth.currentUser;
    return usuario != null && !usuario.isAnonymous;
  }

  // Comprobar si es un usuario anónimo
  bool get esUsuarioAnonimo =>
      _auth.currentUser?.isAnonymous ?? false;

  // Comprobar si tiene email
  bool get tieneEmail =>
      _auth.currentUser?.email != null;

  // Iniciar sesión con email y contraseña
  Future<UserCredential> iniciarSesion({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('Usuario no encontrado');
      } else if (e.code == 'wrong-password') {
        throw Exception('Contraseña incorrecta');
      } else if (e.code == 'invalid-credential') {
        throw Exception('Correo o contraseña incorrectos');
      }
      throw Exception('Error al iniciar sesión: ${e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  // Iniciar sesión anónima
  Future<UserCredential> iniciarSesionAnonima() async {
    try {
      return await _auth.signInAnonymously();
    } catch (e) {
      throw Exception('Error al iniciar sesión anónima: $e');
    }
  }

  // Cerrar sesión
  Future<void> cerrarSesion() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Error al cerrar la sesión: $e');
    }
  }
}
