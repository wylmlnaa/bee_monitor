import 'package:flutter/material.dart';

import '../../core/services/api.dart';
import 'widgets/auth_layout.dart';
import 'widgets/register_form.dart';

/// Halaman daftar: berisi state dan logika. Tampilan ada di widgets/.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> register() async {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.length < 6) {
      setState(
          () => error = 'Isi nama, email, dan password (minimal 6 karakter).');
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await Api.post('/register', {
        'name': name.text.trim(),
        'email': email.text.trim(),
        'password': password.text,
      });
      if (!mounted) return;
      // Kembali ke halaman login sambil mengirim email yang baru didaftarkan
      Navigator.of(context).pop(email.text.trim());
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      subtitle: 'Gabung dan pantau sarang Anda',
      child: RegisterForm(
        name: name,
        email: email,
        password: password,
        loading: loading,
        error: error,
        onRegister: register,
        onBackToLogin: () => Navigator.of(context).pop(),
      ),
    );
  }
}