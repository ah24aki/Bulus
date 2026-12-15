import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';

// Etkinlik QR kodunu okutarak yoklama verir. QR içeriği: bulus:event:ID
class QrScanScreen extends StatefulWidget {
  final int eventId;

  const QrScanScreen({super.key, required this.eventId});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: [BarcodeFormat.qrCode],
  );
  bool _handled = false;
  bool _success = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _fail(String text) {
    showMessage(context, text, error: true);
    // 2 saniye sonra tekrar okumaya izin ver
    Future.delayed(const Duration(seconds: 2), () {
      _handled = false;
    });
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled || capture.barcodes.isEmpty) return;
    final value = capture.barcodes.first.rawValue;
    if (value == null) return;
    _handled = true;

    const prefix = 'bulus:event:';
    if (!value.startsWith(prefix)) {
      _fail('Geçersiz QR kodu');
      return;
    }
    final id = int.tryParse(value.substring(prefix.length));
    if (id != widget.eventId) {
      _fail('Bu QR kodu başka bir etkinliğe ait');
      return;
    }

    try {
      await ApiService.checkin(widget.eventId, Session.user!.id);
      if (!mounted) return;
      setState(() {
        _success = true;
      });
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _fail(errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Yoklama'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF14C9A8), width: 4),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 90,
            child: Text(
              'QR kodu çerçeveye hizala',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          if (_success)
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Color(0xFFDFF5E6),
                      child: Icon(Icons.check, color: Color(0xFF1E9E5A), size: 30),
                    ),
                    SizedBox(height: 10),
                    Text('Katılımın kaydedildi',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
