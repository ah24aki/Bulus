import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';
import 'home_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  int _step = 1;
  bool _hidePassword = true;
  bool _accepted = false;
  bool _loading = false;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  // Password strength: 0 - 4
  int _strength() {
    final p = _password.text;
    int score = 0;
    if (p.length >= 6) score++;
    if (p.length >= 8) score++;
    if (RegExp(r'[0-9]').hasMatch(p)) score++;
    if (RegExp(r'[A-Z!@#$%^&*]').hasMatch(p)) score++;
    return score;
  }

  void _next() {
    if (_fullName.text.trim().isEmpty || !_email.text.contains('@')) {
      showMessage(context, 'Ad soyad ve geçerli bir e-posta gir', error: true);
      return;
    }
    setState(() {
      _step = 2;
    });
  }

  Future<void> _submit() async {
    if (_username.text.trim().isEmpty || _password.text.length < 6) {
      showMessage(context, 'Kullanıcı adı gir, şifre en az 6 karakter olsun', error: true);
      return;
    }
    if (!_accepted) {
      showMessage(context, 'Kullanım koşullarını kabul etmelisin', error: true);
      return;
    }

    setState(() {
      _loading = true;
    });
    try {
      final user = await ApiService.register(
        _fullName.text.trim(),
        _username.text.trim(),
        _email.text.trim(),
        _password.text,
      );
      await Session.save(user);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeShell()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      showMessage(context, errorMessage(e), error: true);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = _strength();
    const labels = ['', 'Zayıf', 'Orta', 'İyi', 'Güçlü'];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step == 2) {
              setState(() {
                _step = 1;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text('Adım $_step / 2',
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: _step / 2,
                  minHeight: 5,
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Hesabını oluştur',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 6),
              const Text('Etkinlikleri takip etmek için birkaç bilgi yeter.',
                  style: TextStyle(color: AppColors.grey)),
              const SizedBox(height: 24),
              if (_step == 1) ...[
                TextField(
                  controller: _fullName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      hintText: 'Ad soyad', prefixIcon: Icon(Icons.person_outline)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      hintText: 'E-posta', prefixIcon: Icon(Icons.mail_outline)),
                ),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _next, child: const Text('Devam')),
              ] else ...[
                TextField(
                  controller: _username,
                  decoration: const InputDecoration(
                      hintText: 'Kullanıcı adı', prefixIcon: Icon(Icons.alternate_email)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: _hidePassword,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Şifre (en az 6 karakter)',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() {
                        _hidePassword = !_hidePassword;
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (int i = 1; i <= 4; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: i <= strength ? AppColors.primary : AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    Text(labels[strength],
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Checkbox(
                      value: _accepted,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() {
                        _accepted = v ?? false;
                      }),
                    ),
                    const Expanded(
                      child: Text('Kullanım koşullarını kabul ediyorum',
                          style: TextStyle(fontSize: 12, color: AppColors.grey)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Hesap oluştur'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
