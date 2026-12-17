import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'product_list_page.dart';

/// Ana giriş ekranı
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  static const _noBorder = OutlineInputBorder(
    borderSide: BorderSide.none,
    borderRadius: BorderRadius.zero,
  );

  // Demo doğrulama: gerçek projede API / Firebase Auth ile değiştirin.
  void _login() {
    if (!_formKey.currentState!.validate()) return;
    if (_userCtrl.text.trim() == 'admin' && _passCtrl.text == '1234') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ProductListPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanıcı adı veya şifre hatalı')),
      );
    }
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.fieldGrey,
        border: _noBorder,
        enabledBorder: _noBorder,
        errorBorder: _noBorder,
        focusedErrorBorder: _noBorder,
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.saveBlue),
          borderRadius: BorderRadius.zero,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Mavi üst bant
          Container(
            width: double.infinity,
            color: AppColors.headerBlue,
            padding: EdgeInsets.fromLTRB(
                30, MediaQuery.paddingOf(context).top + 18, 30, 18),
            child: const Text('BayStok',
                style: TextStyle(fontSize: 32, color: Colors.black)),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo yeri
                        const CircleAvatar(
                          radius: 80,
                          backgroundColor: AppColors.fieldGrey,
                          child: Icon(Icons.inventory_2,
                              size: 64, color: Colors.black45),
                        ),
                        const SizedBox(height: 48),
                        TextFormField(
                          controller: _userCtrl,
                          decoration: _decoration('Kullanıcı Adı'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Zorunlu alan'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: true,
                          decoration: _decoration('Şifre'),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Zorunlu alan' : null,
                          onFieldSubmitted: (_) => _login(),
                        ),
                        const SizedBox(height: 48),
                        SizedBox(
                          width: 210,
                          child: FilledButton(
                            onPressed: _login,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF3A3A3A),
                              foregroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Giriş yap',
                                style: TextStyle(fontSize: 20)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
