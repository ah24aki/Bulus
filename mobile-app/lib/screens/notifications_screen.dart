import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';

class _Note {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  _Note(this.icon, this.color, this.title, this.subtitle);
}

// Bildirimler: katıldığın etkinliklerin hatırlatması ve yeni etkinlikler
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!Session.isLoggedIn) {
      setState(() {
        _loading = false;
      });
      return;
    }
    try {
      final mine = await ApiService.getUserEvents(Session.user!.id);
      final all = await ApiService.getEvents();
      final List<_Note> notes = [];

      // 1) Katıldığın yaklaşan etkinlikler
      final List<Event> joined = List.of(mine['joined']!);
      joined.sort((a, b) => a.startTime.compareTo(b.startTime));
      for (final e in joined) {
        if (e.startTime.isAfter(DateTime.now())) {
          final soon = e.startTime.difference(DateTime.now()).inHours < 24;
          notes.add(_Note(
            soon ? Icons.access_time : Icons.event_available,
            soon ? AppColors.accent : AppColors.primary,
            soon
                ? '${e.title} ${untilText(e.startTime)} başlıyor'
                : '${e.title} için katılımın kayıtlı',
            formatDateTime(e.startTime),
          ));
        }
      }

      // 2) Başkalarının eklediği son etkinlikler
      final List<int> joinedIds = [];
      for (final e in mine['joined']!) {
        joinedIds.add(e.id);
      }
      final List<Event> others = [];
      for (final e in all) {
        if (e.organizerId != Session.user!.id && !joinedIds.contains(e.id)) {
          others.add(e);
        }
      }
      others.sort((a, b) => b.id.compareTo(a.id));
      for (final e in others.take(3)) {
        notes.add(_Note(
          Icons.place_outlined,
          const Color(0xFF3B82F6),
          'Yeni etkinlik: ${e.title}',
          e.address.isEmpty ? formatDateTime(e.startTime) : e.address,
        ));
      }

      if (!mounted) return;
      setState(() {
        _notes
          ..clear()
          ..addAll(notes);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      showMessage(context, errorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (!Session.isLoggedIn) {
      body = const Center(
        child: Text('Bildirimler için giriş yapmalısın.',
            style: TextStyle(color: AppColors.grey)),
      );
    } else if (_notes.isEmpty) {
      body = const Center(
        child: Text('Henüz bildirim yok.', style: TextStyle(color: AppColors.grey)),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: _notes.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFEDF1F4)),
        itemBuilder: (context, index) {
          final n = _notes[index];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: n.color.withAlpha(36),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(n.icon, color: n.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy)),
                      const SizedBox(height: 2),
                      Text(n.subtitle,
                          style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bildirimler')),
      body: body,
    );
  }
}
