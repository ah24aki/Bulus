import 'package:flutter/material.dart';
import '../session.dart';
import '../theme.dart';
import 'welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.map_outlined,
      'title': 'Etkinlikleri haritada gör',
      'text': 'Çevrendeki konser, atölye ve turnuvaları konumlarıyla keşfet.',
    },
    {
      'icon': Icons.event_available,
      'title': 'Tek dokunuşla katıl',
      'text': 'İlgini çeken etkinliğe katıl ve Etkinliklerim sayfasından takip et.',
    },
    {
      'icon': Icons.qr_code_scanner,
      'title': 'QR ile yoklama ver',
      'text': 'Etkinliğe girişte QR kodu okut, katılımın otomatik kaydedilsin.',
    },
  ];

  void _goToWelcome() {
    Session.setSeenOnboarding();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  void _next() {
    if (_currentPage == _pages.length - 1) {
      _goToWelcome();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _goToWelcome,
                child: const Text('Atla', style: TextStyle(color: AppColors.grey)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: Icon(page['icon'], size: 80, color: AppColors.primary),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          page['title'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.navy),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page['text'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14, color: AppColors.grey),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (index) {
                bool active = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ElevatedButton(
                onPressed: _next,
                child: Text(_currentPage == _pages.length - 1 ? 'Başla' : 'İleri'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
