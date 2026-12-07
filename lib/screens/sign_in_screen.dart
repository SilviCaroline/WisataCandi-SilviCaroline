import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;
  bool _busy = false;

  // Navigasi menuju halaman Sign Up
  Future<void> _openSignUp() async {
    final result = await Navigator.pushNamed<dynamic>(
      context,
      '/signup',
    );

    if (!mounted || result is! String) return;

    setState(() {
      _usernameController.text = result;
      _passwordController.clear();
      _errorText = '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pendaftaran berhasil. Silakan Sign In.',
        ),
      ),
    );
  }

  // Fungsi Sign In
  Future<void> _signIn() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorText =
            'Nama pengguna dan kata sandi wajib diisi.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _errorText = '';
    });

    try {
      final success = await context
          .read<AuthProvider>()
          .signIn(username, password);

      if (!mounted) return;

      if (!success) {
        setState(() {
          _errorText =
              'Akun belum terdaftar atau data login salah.';
        });
        return;
      }

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/',
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorText = 'Gagal membaca data pengguna.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Form(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Nama Pengguna
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pengguna',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Kata Sandi
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi',
                    border: const OutlineInputBorder(),
                    errorText: _errorText.isEmpty
                        ? null
                        : _errorText,
                    errorMaxLines: 3,

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword =
                              !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Tombol Sign In
                ElevatedButton(
                  onPressed: _busy ? null : _signIn,
                  child: const Text('Sign In'),
                ),

                const SizedBox(height: 16),

                // Tombol menuju Sign Up
                const Text(
                  'Belum punya akun?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.deepPurple,
                  ),
                ),

                TextButton(
                  onPressed: _busy ? null : _openSignUp,
                  child: const Text(
                    'Daftar di sini.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),

                // Kembali ke halaman utama
                TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/',
                            (route) => false,
                          );
                        },
                  child: const Text('Lanjut tanpa masuk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}