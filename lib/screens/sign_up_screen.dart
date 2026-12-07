import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _busy = false;
  String _errorText = '';

  // Pertemuan 21: validasi masukan; 22–24: simpan akun terenkripsi.
  Future<void> _signUp() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || username.isEmpty || password.isEmpty || _confirmPasswordController.text.isEmpty) {
      setState(() => _errorText = 'Seluruh data wajib diisi.');
      return;
    }
    if (!AuthProvider.validPassword(password)) {
      setState(() => _errorText = 'Minimal 8 karakter, huruf besar, huruf kecil, angka, dan simbol.');
      return;
    }
    if (password != _confirmPasswordController.text) {
      setState(() => _errorText = 'Konfirmasi kata sandi tidak sesuai.');
      return;
    }
    setState(() { _busy = true; _errorText = ''; });
    try {
      final success = await context.read<AuthProvider>().signUp(name, username, password);
      if (!mounted) return;
      if (!success) {
        setState(() => _errorText = 'Sudah ada akun lokal. Silakan Sign In.');
        return;
      }
      Navigator.pop(context, username);
    } catch (_) {
      if (mounted) setState(() => _errorText = 'Gagal menyimpan data pengguna.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add, size: 80, color: Colors.deepPurple),
              const SizedBox(height: 16),
              const Text('Daftar Akun Baru', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 24),
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
              const SizedBox(height: 16),
              TextFormField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Nama Pengguna', prefixIcon: Icon(Icons.account_circle), border: OutlineInputBorder())),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi', prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  errorText: _errorText.isEmpty ? null : _errorText,
                  errorMaxLines: 3,
                  suffixIcon: IconButton(onPressed: () => setState(() => _obscurePassword = !_obscurePassword), icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Kata Sandi', prefixIcon: const Icon(Icons.lock), border: const OutlineInputBorder(),
                  suffixIcon: IconButton(onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword), icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _busy ? null : _signUp, child: const Text('Sign Up'))),
              const SizedBox(height: 16),
              TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Sudah punya akun? Sign In')),
            ],
          )),
        ),
      ),
    );
  }
}
