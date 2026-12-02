import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config.dart';
import '../../core/services/api.dart';
import '../../core/theme/bee_colors.dart';
import '../../core/widgets/bee_snackbar.dart';
import '../admin/admin_dashboard_page.dart';
import '../home/home_page.dart';
import 'register_page.dart';
import 'widgets/auth_layout.dart';
import 'widgets/login_form.dart';

/// Halaman login: berisi state dan logika. Tampilan ada di widgets/.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static bool _googleInitialized = false;

  final email = TextEditingController(text: 'test@example.com');
  final password = TextEditingController();
  bool loading = false;
  String? error;

  void _completeLogin(Map<String, dynamic> data) {
    Api.token = data['token'];
    final user = (data['user'] as Map?) ?? {};
    final userName = (user['name'] ?? '').toString();
    final userRole = (user['role'] ?? 'user').toString();
    final userId = user['id']?.toString();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => userRole == 'admin'
            ? AdminDashboardPage(
                userName: userName,
                currentUserId: userId,
              )
            : HomePage(
                userName: userName,
                userRole: userRole,
                userId: userId,
              ),
      ),
    );
  }

  Future<void> login() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await Api.post(
          '/login', {'email': email.text.trim(), 'password': password.text});
      _completeLogin(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> loginWithGoogle() async {
    if (kIsWeb && googleWebClientId.isEmpty) {
      setState(() {
        error =
            'googleWebClientId di lib/core/config.dart belum diisi. Buat OAuth Web Client ID di Google Cloud Console terlebih dahulu.';
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          clientId:
              kIsWeb && googleWebClientId.isNotEmpty ? googleWebClientId : null,
          serverClientId: !kIsWeb && googleWebClientId.isNotEmpty
              ? googleWebClientId
              : null,
        );
        _googleInitialized = true;
      }

      final payload = <String, dynamic>{};
      if (GoogleSignIn.instance.supportsAuthenticate()) {
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null || idToken.isEmpty) {
          throw Exception('Token Google tidak diterima dari perangkat');
        }
        payload['idToken'] = idToken;
      } else {
        final authz = await GoogleSignIn.instance.authorizationClient
            .authorizeScopes(['email', 'profile']);
        payload['accessToken'] = authz.accessToken;
      }

      try {
        final data = await Api.post('/auth/google', payload);
        _completeLogin(Map<String, dynamic>.from(data as Map));
      } on ApiException catch (e) {
        if (e.data?['code'] == 'GOOGLE_NOT_REGISTERED' && mounted) {
          final profile = (e.data?['googleProfile'] as Map?) ?? {};
          await _promptRegisterWithGoogle(
            payload: payload,
            email: (profile['email'] ?? '').toString(),
            name: (profile['name'] ?? '').toString(),
          );
        } else {
          rethrow;
        }
      }
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        setState(() => error = e.description ?? 'Login Google gagal (${e.code.name})');
      }
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _promptRegisterWithGoogle({
    required Map<String, dynamic> payload,
    required String email,
    required String name,
  }) async {
    final shouldRegister = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.person_add_alt_1_rounded, color: BeeColors.forestDark),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Akun Google Belum Terdaftar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: BeeColors.brownDark,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Akun Google ($email) belum terdaftar di Bee Monitor. '
          'Anda harus daftar terlebih dahulu menggunakan akun Google ini untuk melanjutkan.',
          style: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: BeeColors.brownMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: BeeColors.brownMuted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: BeeColors.forestDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Daftar dengan Google'),
          ),
        ],
      ),
    );

    if (shouldRegister != true || !mounted) return;

    final regData = await Api.post('/auth/google/register', {
      ...payload,
      if (name.isNotEmpty) 'name': name,
    });
    if (!mounted) return;
    showBeeSnack(context, 'Akun Google berhasil didaftarkan');
    _completeLogin(Map<String, dynamic>.from(regData as Map));
  }

  Future<void> openRegister() async {
    final registeredEmail = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
    if (registeredEmail != null && mounted) {
      email.text = registeredEmail;
      password.clear();
      showBeeSnack(context, 'Akun dibuat. Silakan masuk.');
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: LoginForm(
        email: email,
        password: password,
        loading: loading,
        error: error,
        onLogin: login,
        onGoogleLogin: loginWithGoogle,
        onRegister: openRegister,
      ),
    );
  }
}