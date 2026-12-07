import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lostfound/core/theme.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/widgets/fade_slide_in.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _nimCtrl, _emailCtrl, _phoneCtrl, _passwordCtrl, _confirmCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _nameCtrl.text.trim(),
      nim: _nimCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      // AuthGate otomatis menampilkan beranda; tutup layar register.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Registrasi gagal')),
      );
    }
  }

  Widget _field({
    required int order,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscure = false,
  }) {
    return FadeSlideIn(
      delay: Duration(milliseconds: 60 + order * 50),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          decoration: appInputDecoration(context, label: label, icon: icon),
          validator: validator,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.brandGradient),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 24, 20),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Kembali',
                        color: Colors.white,
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Buat akun baru',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Gabung dan bantu teman menemukan barangnya',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _field(
                              order: 0,
                              controller: _nameCtrl,
                              label: 'Nama lengkap',
                              icon: Icons.person_outline_rounded,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Nama wajib diisi'
                                  : null,
                            ),
                            _field(
                              order: 1,
                              controller: _nimCtrl,
                              label: 'NIM (opsional)',
                              icon: Icons.badge_outlined,
                            ),
                            _field(
                              order: 2,
                              controller: _emailCtrl,
                              label: 'Email',
                              icon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => (v == null || !v.contains('@'))
                                  ? 'Masukkan email yang valid'
                                  : null,
                            ),
                            _field(
                              order: 3,
                              controller: _phoneCtrl,
                              label: 'Nomor HP (untuk serah terima barang)',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              validator: (v) =>
                                  RegExp(r'^\+?[0-9]{9,15}$').hasMatch((v ?? '').trim())
                                      ? null
                                      : 'Masukkan nomor HP yang valid',
                            ),
                            _field(
                              order: 4,
                              controller: _passwordCtrl,
                              label: 'Password (minimal 8 karakter)',
                              icon: Icons.lock_outline_rounded,
                              obscure: true,
                              validator: (v) => (v == null || v.length < 8)
                                  ? 'Minimal 8 karakter'
                                  : null,
                            ),
                            _field(
                              order: 5,
                              controller: _confirmCtrl,
                              label: 'Konfirmasi password',
                              icon: Icons.lock_reset_rounded,
                              obscure: true,
                              validator: (v) =>
                                  v != _passwordCtrl.text ? 'Password tidak sama' : null,
                            ),
                            const SizedBox(height: 8),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 420),
                              child: FilledButton(
                                onPressed: isLoading ? null : _submit,
                                child: isLoading
                                    ? SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      )
                                    : const Text('Daftar'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
