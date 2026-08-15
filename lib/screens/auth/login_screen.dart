import 'package:flutter/material.dart';
import '../../database/db.dart';
import '../../utils/theme.dart';
import '../dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _u = TextEditingController();
  final _p = TextEditingController();
  bool _loading = false;
  bool _hide = true;
  String? _err;

  Future<void> _login() async {
    setState(() { _loading = true; _err = null; });
    final user = await DB.login(_u.text.trim(), _p.text.trim());
    if (!mounted) return;
    if (user != null) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => DashboardScreen(user: user)));
    } else {
      setState(() { _err = 'نام کاربری یا رمز عبور اشتباه است'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [AppColors.blueDark, AppColors.blue, AppColors.blueLight],
          ),
        ),
        child: SafeArea(child: Center(child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle),
              child: const Icon(Icons.storefront_rounded,
                  size: 64, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text('حسابداری میدان',
                style: TextStyle(color: Colors.white,
                    fontSize: 26, fontWeight: FontWeight.bold)),
            const Text('میوه و تره‌بار',
                style: TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                TextField(controller: _u,
                    decoration: const InputDecoration(
                        labelText: 'نام کاربری',
                        prefixIcon: Icon(Icons.person_outline))),
                const SizedBox(height: 14),
                TextField(controller: _p, obscureText: _hide,
                    onSubmitted: (_) => _login(),
                    decoration: InputDecoration(
                        labelText: 'رمز عبور',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                            icon: Icon(_hide ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () => setState(() => _hide = !_hide)))),
                if (_err != null) ...[
                  const SizedBox(height: 10),
                  Text(_err!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 20),
                SizedBox(width: double.infinity,
                    child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        child: _loading
                            ? const SizedBox(height: 20, width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                            : const Text('ورود به سیستم'))),
                const SizedBox(height: 8),
                const Text('کاربر: admin | رمز: admin123',
                    style: TextStyle(color: AppColors.textLight, fontSize: 11)),
              ]),
            ),
          ]),
        ))),
      ),
    ),
  );
}
