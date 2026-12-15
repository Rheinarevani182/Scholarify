// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/session.dart';
import '../core/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool register = false, busy = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
    });
    try {
      if (register) {
        await session.register(
            name.text.trim(), email.text.trim(), password.text);
      } else {
        await session.signIn(email.text.trim(), password.text);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selamat datang di Scholarify!')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                  key: form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_ios_new)),
                        const SizedBox(height: 25),
                        Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                                color: const Color(0xFFE5EFFF),
                                borderRadius: BorderRadius.circular(20)),
                            child: const Icon(Icons.auto_awesome,
                                color: blue, size: 35)),
                        const SizedBox(height: 25),
                        Text(
                            register
                                ? 'Mulai perjalananmu.'
                                : 'Selamat datang kembali.',
                            style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 12),
                        Text(
                            register
                                ? 'Buat akun untuk favorit, pengingat, dan publikasi.'
                                : 'Masuk untuk mengakses fitur personal Scholarify.',
                            style: const TextStyle(color: muted, height: 1.6)),
                        const SizedBox(height: 30),
                        if (register) ...[
                          _label('Nama lengkap'),
                          TextFormField(
                              controller: name,
                              validator: (v) => v == null || v.trim().length < 2
                                  ? 'Masukkan nama lengkap'
                                  : null,
                              decoration:
                                  const InputDecoration(hintText: 'Nama kamu')),
                          const SizedBox(height: 16)
                        ],
                        _label('Email'),
                        TextFormField(
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => v != null && v.contains('@')
                                ? null
                                : 'Email tidak valid',
                            decoration: const InputDecoration(
                                hintText: 'nama@email.com')),
                        const SizedBox(height: 16),
                        _label('Kata sandi'),
                        TextFormField(
                            controller: password,
                            obscureText: true,
                            validator: (v) => v == null || v.length < 8
                                ? 'Minimal 8 karakter'
                                : null,
                            decoration: const InputDecoration(
                                hintText: 'Minimal 8 karakter')),
                        const SizedBox(height: 25),
                        SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                                onPressed: busy ? null : submit,
                                child: Text(busy
                                    ? 'Memproses...'
                                    : register
                                        ? 'Buat Akun'
                                        : 'Masuk ke Scholarify'))),
                        const SizedBox(height: 15),
                        Center(
                            child: TextButton(
                                onPressed: busy
                                    ? null
                                    : () => setState(() {
                                          register = !register;
                                        }),
                                child: Text(register
                                    ? 'Sudah punya akun? Masuk'
                                    : 'Belum punya akun? Daftar gratis'))),
                        const SizedBox(height: 5),
                        Center(
                            child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Lanjutkan tanpa login',
                                    style: TextStyle(color: muted)))),
                      ])))));
  Widget _label(String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)));
}
