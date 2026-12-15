import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/event.dart';
import '../theme.dart';
import '../utils.dart';

// Düzenleyen için: katılımcıların okutacağı QR kodunu gösterir
class QrShowScreen extends StatelessWidget {
  final Event event;

  const QrShowScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yoklama QR kodu')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: QrImageView(
                  data: 'bulus:event:${event.id}',
                  size: 240,
                ),
              ),
              const SizedBox(height: 22),
              Text(event.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 6),
              Text(formatDateTime(event.startTime),
                  style: const TextStyle(color: AppColors.grey)),
              const SizedBox(height: 16),
              const Text(
                'Katılımcılar bu kodu uygulamadan okutarak yoklama verir.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
