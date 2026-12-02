import 'package:flutter/material.dart';

import '../../../core/config.dart';
import '../../../core/theme/bee_colors.dart';
import '../../../core/widgets/bee_form_kit.dart';

/// Isi form login. Hanya tampilan; logika ada di LoginPage.
class LoginForm extends StatefulWidget {
  final TextEditingController email;
  final TextEditingController password;
  final bool loading;
  final String? error;
  final VoidCallback onLogin;
  final VoidCallback? onGoogleLogin;
  final VoidCallback onRegister;

  const LoginForm({
    super.key,
    required this.email,
    required this.password,
    required this.loading,
    required this.error,
    required this.onLogin,
    this.onGoogleLogin,
    required this.onRegister,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) {
    final loading = widget.loading;
    final error = widget.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Selamat datang',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.6,
            color: BeeColors.brownDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Masuk untuk memantau suhu, berat, dan suara koloni Anda.',
          style: TextStyle(
            fontSize: 14.5,
            height: 1.4,
            color: BeeColors.brownMuted,
          ),
        ),
        const SizedBox(height: 24),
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
            if (!loading) widget.onLogin();
          },
          style: const TextStyle(
            color: BeeColors.brownDark,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: BeeColors.brown,
          decoration: beeInputDecoration(
            'Password',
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
          label: 'Masuk',
          icon: Icons.login_rounded,
          loading: loading,
          onPressed: widget.onLogin,
        ),
        if (widget.onGoogleLogin != null) ...[
          const SizedBox(height: 12),
          BeeSecondaryButton(
            label: 'Masuk dengan Google',
            icon: Icons.g_mobiledata_rounded,
            onPressed: loading ? null : widget.onGoogleLogin,
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: Divider(color: BeeColors.cardBorder)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'atau',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: BeeColors.brownMuted.withAlpha(180),
                ),
              ),
            ),
            const Expanded(child: Divider(color: BeeColors.cardBorder)),
          ],
        ),
        const SizedBox(height: 16),
        BeeSecondaryButton(
          label: 'Belum punya akun? Daftar',
          icon: Icons.person_add_alt_1_rounded,
          onPressed: loading ? null : widget.onRegister,
        ),
        const SizedBox(height: 20),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: BeeColors.cardBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.dns_outlined,
                    size: 14, color: BeeColors.brownMuted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    baseUrl,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: BeeColors.brownMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
