import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/guest_sheet.dart';
import '../widgets/osm_layers.dart';
import '../widgets/state_views.dart';
import 'qr_scan_screen.dart';
import 'qr_show_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  Event? _event;
  bool _joined = false;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final event = await ApiService.getEvent(widget.eventId);

      // Kullanıcı bu etkinliğe katılmış mı?
      bool joined = false;
      if (Session.isLoggedIn) {
        final mine = await ApiService.getUserEvents(Session.user!.id);
        for (final e in mine['joined']!) {
          if (e.id == event.id) {
            joined = true;
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _event = event;
        _joined = joined;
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

  bool get _isOrganizer {
    return Session.isLoggedIn && _event != null && Session.user!.id == _event!.organizerId;
  }

  Future<void> _join() async {
    if (!requireLogin(context)) return;
    setState(() {
      _busy = true;
    });
    try {
      await ApiService.joinEvent(_event!.id, Session.user!.id);
      if (!mounted) return;
      showMessage(context, 'Katılım kaydedildi');
      await _load();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, errorMessage(e), error: true);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _scan() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => QrScanScreen(eventId: _event!.id)),
    );
    if (ok == true) {
      _load();
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Etkinlik silinsin mi?'),
        content: const Text('Bu işlem geri alınamaz.'),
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
      await ApiService.deleteEvent(_event!.id, Session.user!.id);
      if (!mounted) return;
      showMessage(context, 'Etkinlik silindi');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, errorMessage(e), error: true);
    }
  }

  Widget _infoRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navy)),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    // Geçmiş etkinliğe katılım kapalı
    if (!_isOrganizer && !_joined && isPast(_event!.startTime)) {
      return OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Text('Bu etkinlik sona erdi'),
      );
    }
    if (_isOrganizer) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => QrShowScreen(event: _event!)),
              ),
              icon: const Icon(Icons.qr_code),
              label: const Text('QR kodunu göster'),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 54,
            height: 50,
            child: OutlinedButton(
              onPressed: _delete,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Icon(Icons.delete_outline),
            ),
          ),
        ],
      );
    }

    if (_joined) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.check),
              label: const Text('Katıldın'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Yoklama ver'),
            ),
          ),
        ],
      );
    }

    return ElevatedButton(
      onPressed: _busy ? null : _join,
      child: _busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
          : const Text('Katıl'),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: _error ?? 'Etkinlik bulunamadı',
          onRetry: () {
            setState(() {
              _loading = true;
            });
            _load();
          },
        ),
      );
    }

    final e = _event!;
    final position = LatLng(e.latitude, e.longitude);
    final capacityText = (e.capacity == null || e.capacity == 0)
        ? '${e.attendeeCount} katılımcı'
        : '${e.attendeeCount} / ${e.capacity} katılımcı';

    return Scaffold(
      body: Column(
        children: [
          // ---- Harita ----
          SizedBox(
            height: 230,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: position,
                    initialZoom: 15,
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                  ),
                  children: [
                    osmTileLayer(),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: position,
                          width: 54,
                          height: 54,
                          alignment: Alignment.topCenter,
                          child: pinIcon(categoryColor(e.category), size: 54),
                        ),
                      ],
                    ),
                    osmAttribution(),
                  ],
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.navy),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---- Bilgiler ----
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (e.category.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(e.category,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0B6B6B))),
                    ),
                  const SizedBox(height: 10),
                  Text(e.title,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.navy)),
                  const SizedBox(height: 16),
                  _infoRow(Icons.calendar_today_outlined, formatDate(e.startTime),
                      '${formatTime(e.startTime)} · ${untilText(e.startTime)}'),
                  _infoRow(Icons.place_outlined,
                      e.address.isEmpty ? 'Konum haritada' : e.address, 'Bingöl'),
                  _infoRow(Icons.person_outline, e.organizerName, 'Düzenleyen'),
                  _infoRow(Icons.people_outline, capacityText, ''),
                  if (e.capacity != null && e.capacity! > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14, left: 52),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (e.attendeeCount / e.capacity!).clamp(0.0, 1.0).toDouble(),
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          color: e.attendeeCount >= e.capacity! ? AppColors.danger : AppColors.primary,
                        ),
                      ),
                    ),
                  if (e.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    const Text('Açıklama',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navy)),
                    const SizedBox(height: 6),
                    Text(e.description,
                        style: const TextStyle(fontSize: 13, color: AppColors.grey, height: 1.5)),
                  ],
                ],
              ),
            ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
          child: _buildButtons(),
        ),
      ),
    );
  }
}
