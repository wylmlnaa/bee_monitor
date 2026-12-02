import 'package:flutter/material.dart';

import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Isi form daftar. Hanya tampilan; logika ada di RegisterPage.
class RegisterForm extends StatefulWidget {
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController password;
  final bool loading;
  final String? error;
  final VoidCallback onRegister;
  final VoidCallback onBackToLogin;

  const RegisterForm({
    super.key,
    required this.name,
    required this.email,
    required this.password,
    required this.loading,
    required this.error,
    required this.onRegister,
    required this.onBackToLogin,
  });

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) {
    final loading = widget.loading;
    final error = widget.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Buat akun baru',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.6,
            color: BeeColors.brownDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Daftar untuk mulai memantau sarang lebah Anda.',
          style: TextStyle(
            fontSize: 14.5,
            height: 1.4,
            color: BeeColors.brownMuted,
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: widget.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          style: const TextStyle(
            color: BeeColors.brownDark,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Nama lengkap',
            Icons.person_outline_rounded,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: widget.email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          style: const TextStyle(
            color: BeeColors.brownDark,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Email',
            Icons.mail_outline_rounded,
            hintText: 'nama@email.com',
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: widget.password,
          obscureText: hidePassword,
          onSubmitted: (_) {
            if (!loading) widget.onRegister();
          },
          style: const TextStyle(
            color: BeeColors.brownDark,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Password (minimal 6 karakter)',
            Icons.lock_outline_rounded,
            suffix: IconButton(
              tooltip:
                  hidePassword ? 'Tampilkan password' : 'Sembunyikan password',
              onPressed: () => setState(() => hidePassword = !hidePassword),
              icon: Icon(hidePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 14),
          BeeErrorBox(error),
        ],
        const SizedBox(height: 22),
        BeePrimaryButton(
          label: 'Daftar Sekarang',
          icon: Icons.check_circle_outline_rounded,
          loading: loading,
          onPressed: widget.onRegister,
        ),
        const SizedBox(height: 12),
        BeeSecondaryButton(
          label: 'Sudah punya akun? Masuk',
          icon: Icons.arrow_back_rounded,
          onPressed: loading ? null : widget.onBackToLogin,
        ),
      ],
    );
  }
}
