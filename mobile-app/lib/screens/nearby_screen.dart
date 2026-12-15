import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/event_card.dart';
import '../widgets/state_views.dart';
import 'event_detail_screen.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  List<Event> _events = [];
  bool _loading = true;
  String? _error;
  double _radius = 25; // km
  bool _useCampus = false; // true: use the campus center
  LatLng? _myPosition;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await _locate();
    if (_myPosition == null) {
      _useCampus = true; // no location: fall back to the campus center
    }
    await _load();
  }

  Future<void> _locate() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      _myPosition = LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Konum alınamadı: $e');
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final center = (_useCampus || _myPosition == null) ? kDefaultCenter : _myPosition!;
    try {
      final events = await ApiService.getNearby(center.latitude, center.longitude, _radius);
      if (!mounted) return;
      setState(() {
        _events = events;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorMessage(e);
      });
    }
  }

  Widget _chip(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.navy : const Color(0xFFF2F5F8),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: active ? Colors.white : AppColors.grey,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yakınımda')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                const Icon(Icons.place, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  _useCampus ? 'Kampüs merkezi' : 'Konumum',
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _chip('5 km', _radius == 5, () {
                  _radius = 5;
                  _load();
                }),
                const SizedBox(width: 8),
                _chip('25 km', _radius == 25, () {
                  _radius = 25;
                  _load();
                }),
                const SizedBox(width: 8),
                _chip('100 km', _radius == 100, () {
                  _radius = 100;
                  _load();
                }),
                const Spacer(),
                _chip(_useCampus ? 'Konumuma geç' : 'Kampüse geç', false, () {
                  _useCampus = !_useCampus;
                  _load();
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const SkeletonList();
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: _events.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 40),
                EmptyView(
                  icon: Icons.near_me_outlined,
                  title: 'Bu çevrede etkinlik yok',
                  subtitle: 'Yarıçapı büyütmeyi dene ya da kampüs merkezini seç.',
                  buttonText: '100 km göster',
                  onPressed: () {
                    _radius = 100;
                    _load();
                  },
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: _events.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final e = _events[index];
                return EventCard(
                  event: e,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)),
                    );
                    _load();
                  },
                );
              },
            ),
    );
  }
}
