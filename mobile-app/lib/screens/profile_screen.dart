import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/guest_sheet.dart';
import 'notifications_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _joined = 0;
  int _created = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    if (!Session.isLoggedIn) return;
    try {
      final data = await ApiService.getUserEvents(Session.user!.id);
      if (!mounted) return;
      setState(() {
        _joined = data['joined']!.length;
        _created = data['created']!.length;
      });
    } catch (e) {
      debugPrint('İstatistik alınamadı: $e');
    }
  }

  // Badge count based on attendance and organized events
  int _badgeCount() {
    int count = 0;
    if (_joined >= 1) count++;
    if (_joined >= 3) count++;
    if (_created >= 1) count++;
    return count;
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    String result = '';
    for (final p in parts) {
      if (p.isNotEmpty && result.length < 2) {
        result += p[0].toUpperCase();
      }
    }
    return result.isEmpty ? '?' : result;
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Çıkış yapılsın mı?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Çıkış yap', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await Session.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Widget _statCard(String number, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x1F0B2540), blurRadius: 14, offset: Offset(0, 5)),
          ],
        ),
        child: Column(
          children: [
            Text(number,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(IconData icon, String text, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFEDF1F4))),
        ),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppColors.primary, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: color ?? AppColors.navy)),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFB4C0CB)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Session.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.visibility_outlined, size: 48, color: AppColors.primary),
                const SizedBox(height: 14),
                const Text('Misafir olarak geziyorsun',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navy)),
                const SizedBox(height: 6),
                const Text('Etkinliklere katılmak için hesap oluştur.',
                    style: TextStyle(color: AppColors.grey)),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => showGuestSheet(context),
                  child: const Text('Giriş yap veya hesap oluştur'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final user = Session.user!;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 70, bottom: 56),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.navy, AppColors.primary],
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.accent,
                    child: Text(_initials(user.fullName),
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  Text(user.fullName,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text('@${user.username} · ${user.email}',
                      style: const TextStyle(fontSize: 12, color: Colors.white70)),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    _statCard('$_joined', 'Katıldığım'),
                    const SizedBox(width: 10),
                    _statCard('$_created', 'Oluşturduğum'),
                    const SizedBox(width: 10),
                    _statCard('${_badgeCount()}', 'Rozet'),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
              child: Column(
                children: [
                  _menuItem(Icons.notifications_none, 'Bildirimler', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    );
                  }),
                  _menuItem(Icons.place_outlined, 'Konum izni', () {
                    Geolocator.openAppSettings();
                  }),
                  _menuItem(Icons.info_outline, 'Hakkında', () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Buluş',
                      applicationVersion: '1.0.0',
                      children: const [
                        Text('Etkinlikleri haritada oluştur, keşfet ve takip et.'),
                      ],
                    );
                  }),
                  _menuItem(Icons.logout, 'Çıkış yap', _logout, color: AppColors.danger),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
