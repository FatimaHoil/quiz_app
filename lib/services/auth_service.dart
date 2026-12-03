import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Error con mensaje listo para mostrar al usuario.
class AppException implements Exception {
  AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  Stream<User?> get userChanges => _auth.userChanges();
  User? get currentUser => _auth.currentUser;

  /// Inicio de sesión de jugador.
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Inicio de sesión de administrador: si la cuenta no tiene
  /// role == 'admin' en users/{uid}, se cierra la sesión y se rechaza.
  Future<void> signInAsAdmin(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    var isAdmin = false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .get();
      isAdmin = doc.data()?['role'] == 'admin';
    } catch (_) {}
    if (!isAdmin) {
      await _auth.signOut();
      throw AppException('Esta cuenta no tiene permisos de administrador.');
    }
  }

  /// Registro: siempre crea una cuenta de jugador (role = 'user').
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();

  static String errorMessage(Object error) {
    if (error is AppException) return error.message;
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'El correo no tiene un formato válido.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Correo o contraseña incorrectos.';
        case 'user-disabled':
          return 'Esta cuenta fue deshabilitada.';
        case 'email-already-in-use':
          return 'Ya existe una cuenta con ese correo.';
        case 'weak-password':
          return 'La contraseña es muy débil (mínimo 6 caracteres).';
        case 'network-request-failed':
          return 'Sin conexión. Revisa tu internet.';
        case 'too-many-requests':
          return 'Demasiados intentos. Espera un momento e intenta de nuevo.';
        case 'operation-not-allowed':
          return 'Activa "Correo/contraseña" en Firebase › Authentication.';
        default:
          return error.message ?? 'Error de autenticación (${error.code}).';
      }
    }
    return 'Ocurrió un error inesperado: $error';
  }
}
