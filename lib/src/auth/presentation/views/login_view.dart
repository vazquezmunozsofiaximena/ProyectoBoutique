import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/src/auth/data/repository/auth_repository.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthRepository>(context, listen: false);
      if (_isLogin) {
        await auth.signInWithEmailAndPassword(_emailController.text, _passwordController.text);
      } else {
        await auth.createUserWithEmailAndPassword(_emailController.text, _passwordController.text);
      }
      // No es necesario navegar manualmente, el `authStateChanges` en el router se encargará.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
       if (mounted) {
         setState(() => _isLoading = false);
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Login' : 'Registro')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email'), validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
                TextFormField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Contraseña'), obscureText: true, validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
                const SizedBox(height: 20),
                _isLoading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _submit, child: Text(_isLogin ? 'ENTRAR' : 'REGISTRAR')),
                TextButton(onPressed: () => setState(() => _isLogin = !_isLogin), child: Text(_isLogin ? 'Crear una cuenta' : 'Ya tengo una cuenta')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
