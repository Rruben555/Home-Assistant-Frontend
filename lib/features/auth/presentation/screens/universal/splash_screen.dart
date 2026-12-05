import 'package:flutter/material.dart';
import '../../../../../app/routes/app_routes.dart';
import '../../../../../cores/config/app_config.dart';
import '../../widgets/auth_widgets.dart';

/// Layar pembuka: sambutan singkat dengan tombol Masuk dan Daftar.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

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
        ),
      );
}
