import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'theme.dart';

// Bingöl Üniversitesi civarı: konum alınamazsa harita buradan açılır
final LatLng kDefaultCenter = LatLng(38.8847, 40.4980);

const List<String> kCategories = ['Müzik', 'Spor', 'Eğitim', 'Sosyal', 'Kültür'];

Color categoryColor(String category) {
  switch (category) {
    case 'Müzik':
      return AppColors.accent;
    case 'Spor':
      return const Color(0xFF3B82F6);
    case 'Eğitim':
      return AppColors.primary;
    case 'Sosyal':
      return const Color(0xFFF5A524);
    case 'Kültür':
      return const Color(0xFF8B5CF6);
    default:
      return AppColors.grey;
  }
}

const List<String> _months = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
];

String monthShort(DateTime d) => _months[d.month - 1].substring(0, 3).toUpperCase();

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatTime(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatDateTime(DateTime d) => '${formatDate(d)} · ${formatTime(d)}';

// Hata nesnesini kullanıcıya gösterilecek metne çevirir
String errorMessage(Object e) {
  if (e is SocketException || e is TimeoutException) {
    return 'Sunucuya bağlanılamadı. Sunucunun çalıştığından emin ol.';
  }
  return e.toString().replaceFirst('Exception: ', '');
}

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: error ? AppColors.danger : AppColors.navy,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

// "2 saat sonra", "3 gün sonra" gibi metin üretir
String untilText(DateTime t) {
  final diff = t.difference(DateTime.now());
  if (diff.isNegative) {
    return 'Başladı';
  }
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes} dk sonra';
  }
  if (diff.inHours < 24) {
    return '${diff.inHours} saat sonra';
  }
  return '${diff.inDays} gün sonra';
}

bool isPast(DateTime t) => t.isBefore(DateTime.now());
