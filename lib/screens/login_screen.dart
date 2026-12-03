import 'package:flutter/material.dart';

import '../main.dart' show kPrimary;
import '../services/auth_service.dart';

/// Inicio de sesión / registro.
/// - Jugadores: pueden iniciar sesión o crear cuenta.
/// - adminMode: solo inicio de sesión, y exige role == 'admin'.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.adminMode = false});
  final bool adminMode;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (widget.adminMode) {
        await AuthService.instance.signInAsAdmin(_email.text, _password.text);
      } else if (_isLogin) {
        await AuthService.instance.signIn(_email.text, _password.text);
      } else {
        await AuthService.instance.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
      }
      // Cierra esta pantalla: AuthGate (debajo) ya muestra la pantalla correcta.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) _message(AuthService.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _message('Escribe tu correo arriba y vuelve a pulsar.');
      return;
    }
    try {
      await AuthService.instance.sendPasswordReset(email);
      if (mounted) {
        _message('Te enviamos un correo para restablecer tu contraseña.');
      }
    } catch (e) {
      if (mounted) _message(AuthService.errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.adminMode;
    final title = admin
        ? 'Acceso administrador'
        : (_isLogin ? 'Bienvenido de nuevo' : 'Crea tu cuenta');
    final subtitle = admin
        ? 'Solo para administradores. Aquí puedes crear categorías y preguntas.'
        : (_isLogin
              ? 'Inicia sesión para guardar tu progreso y puntuaciones.'
              : 'Regístrate para guardar tu progreso y puntuaciones.');

    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 28),
                if (!admin && !_isLogin) ...[
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Nombre',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Escribe tu nombre'
                        : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return 'Escribe tu correo';
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Correo no válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _hidePassword,
                  decoration: InputDecoration(
                    hintText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  validator: (v) => v == null || v.length < 6
                      ? 'Mínimo 6 caracteres'
                      : null,
                  onFieldSubmitted: (_) => _loading ? null : _submit(),
                ),
                if (_isLogin || admin)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _loading ? null : _forgotPassword,
                      child: const Text('¿Olvidaste tu contraseña?'),
                    ),
                  )
                else
                  const SizedBox(height: 14),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isLogin || admin ? 'Iniciar Sesión' : 'Crear cuenta'),
                ),
                if (!admin) ...[
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isLogin ? '¿Aún no tienes cuenta?' : '¿Ya tienes cuenta?',
                      ),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => setState(() => _isLogin = !_isLogin),
                        child: Text(
                          _isLogin ? 'Regístrate' : 'Inicia sesión',
                          style: const TextStyle(
                            color: kPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
