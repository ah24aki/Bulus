import 'package:flutter/material.dart';
import '../session.dart';
import '../theme.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';

// Giriş yapmamış (misafir) kullanıcı için uyarı penceresi
void showGuestSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.lock_outline, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: 14),
            const Text(
              'Devam etmek için hesap gerekli',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navy),
            ),
            const SizedBox(height: 6),
            const Text(
              'Etkinliğe katılmak ve etkinlik eklemek için giriş yap ya da hesap oluştur.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(sheetContext);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
              },
              child: const Text('Hesap oluştur'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.pop(sheetContext);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Giriş yap'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Şimdilik gezmeye devam et',
                  style: TextStyle(color: AppColors.grey)),
            ),
          ],
        ),
      );
    },
  );
}

// Kullanıcı giriş yapmışsa true döner; yapmamışsa uyarıyı açar ve false döner
bool requireLogin(BuildContext context) {
  if (Session.isLoggedIn) {
    return true;
  }
  showGuestSheet(context);
  return false;
}
