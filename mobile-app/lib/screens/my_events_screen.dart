import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/event_card.dart';
import '../widgets/guest_sheet.dart';
import '../widgets/state_views.dart';
import 'event_detail_screen.dart';
import 'qr_scan_screen.dart';
import 'qr_show_screen.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  List<Event> _joined = [];
  List<Event> _created = [];
  bool _loading = true;
  String? _error;
  int _tab = 0; // 0: katıldıklarım, 1: oluşturduklarım

  @override
  void initState() {
    super.initState();
    if (Session.isLoggedIn) {
      _load();
    } else {
      _loading = false;
    }
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getUserEvents(Session.user!.id);
      if (!mounted) return;
      setState(() {
        _joined = data['joined']!;
        _created = data['created']!;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorMessage(e);
      });
    }
  }

  Future<void> _delete(Event e) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Etkinlik silinsin mi?'),
        content: Text('"${e.title}" kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sil', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ApiService.deleteEvent(e.id, Session.user!.id);
      if (!mounted) return;
      showMessage(context, 'Etkinlik silindi');
      _load();
    } catch (err) {
      if (!mounted) return;
      showMessage(context, errorMessage(err), error: true);
    }
  }

  Widget _statusChip(Event e) {
    final upcoming = e.startTime.isAfter(DateTime.now());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: upcoming ? AppColors.mint : const Color(0xFFEEF2F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        upcoming ? 'Yaklaşan' : 'Tamamlandı',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: upcoming ? const Color(0xFF0B6B6B) : AppColors.grey,
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? const [BoxShadow(color: Color(0x1A0B2540), blurRadius: 6, offset: Offset(0, 2))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: active ? AppColors.navy : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardFor(Event e) {
    Widget actions;
    if (_tab == 0) {
      actions = Row(
        children: [
          _statusChip(e),
          const Spacer(),
          TextButton.icon(
            onPressed: () async {
              final ok = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => QrScanScreen(eventId: e.id)),
              );
              if (ok == true) _load();
            },
            icon: const Icon(Icons.qr_code_scanner, size: 18),
            label: const Text('Yoklama ver'),
          ),
        ],
      );
    } else {
      actions = Row(
        children: [
          _statusChip(e),
          const Spacer(),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => QrShowScreen(event: e)),
            ),
            icon: const Icon(Icons.qr_code, size: 18),
            label: const Text('QR göster'),
          ),
          IconButton(
            onPressed: () => _delete(e),
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
          ),
        ],
      );
    }

    return EventCard(
      event: e,
      bottom: actions,
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)),
        );
        _load();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Session.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Etkinliklerim')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 48, color: AppColors.primary),
                const SizedBox(height: 14),
                const Text('Etkinliklerini görmek için giriş yap',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy)),
                const SizedBox(height: 18),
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

    final list = _tab == 0 ? _joined : _created;

    return Scaffold(
      appBar: AppBar(title: const Text('Etkinliklerim')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F5F8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                _tabButton('Katıldıklarım (${_joined.length})', 0),
                _tabButton('Oluşturduklarım (${_created.length})', 1),
              ],
            ),
          ),
          Expanded(child: _buildBody(list)),
        ],
      ),
    );
  }

  Widget _buildBody(List<Event> list) {
    if (_loading) {
      return const SkeletonList();
    }
    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: () {
          setState(() {
            _loading = true;
          });
          _load();
        },
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: list.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 40),
                _tab == 0
                    ? const EmptyView(
                        icon: Icons.event_available_outlined,
                        title: 'Henüz bir etkinliğe katılmadın',
                        subtitle: 'Haritadan bir etkinlik seç ve Katıl düğmesine dokun.',
                      )
                    : const EmptyView(
                        icon: Icons.add_location_alt_outlined,
                        title: 'Henüz etkinlik oluşturmadın',
                        subtitle: 'Harita ekranındaki + düğmesiyle ilk etkinliğini ekle.',
                      ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _cardFor(list[index]),
            ),
    );
  }
}
