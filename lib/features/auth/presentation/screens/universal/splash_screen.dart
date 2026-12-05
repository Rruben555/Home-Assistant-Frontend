import 'package:flutter/material.dart';
import '../../../../../app/routes/app_routes.dart';
import '../../../../../cores/config/app_config.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/auth_widgets.dart';

/// Layar pembuka: memeriksa sesi tersimpan, lalu tampil Welcome + Masuk / Daftar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.auth});
  final AuthController auth;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final ok = await widget.auth.restoreSession();
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.family, (_) => false);
    } else {
      setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: AuthLogo()),
            const SizedBox(height: 28),
            const Text(
              'Selamat Datang',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AuthColors.text),
            ),
            const SizedBox(height: 8),
            Text(
              AppConfig.appName,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AuthColors.muted),
            ),
            const SizedBox(height: 48),
            if (_checking)
              const Center(child: CircularProgressIndicator())
            else ...[
              AuthButton(
                label: 'Masuk',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.signIn),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AuthColors.primary,
                    side: const BorderSide(color: AuthColors.primary, width: 1.6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
                  child: const Text('Daftar'),
                ),
              ),
            ],
          ],
        ),
      );
}