import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/guest_sheet.dart';
import '../widgets/osm_layers.dart';
import 'add_event_screen.dart';
import 'event_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<Event> _events = [];
  Event? _selected;
  String _category = 'Tümü';
  String _search = '';
  bool _loading = true;
  LatLng? _myPosition;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadEvents();
    _locate();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // Fetch events from the server
  Future<void> _loadEvents() async {
    try {
      final events = await ApiService.getEvents();
      if (!mounted) return;
      setState(() {
        _events = events;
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

  // Get the user's location (asks for permission)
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
      if (!mounted) return;
      setState(() {
        _myPosition = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      debugPrint('Konum alınamadı: $e');
    }
  }

  // Events matching the search and category filter
  List<Event> _filteredEvents() {
    final List<Event> result = [];
    for (final e in _events) {
      final matchesCategory = _category == 'Tümü' || e.category == _category;
      final matchesSearch =
          _search.isEmpty || e.title.toLowerCase().contains(_search.toLowerCase());
      if (matchesCategory && matchesSearch) {
        result.add(e);
      }
    }
    return result;
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    for (final e in _filteredEvents()) {
      final selected = _selected != null && _selected!.id == e.id;
      markers.add(
        Marker(
          point: LatLng(e.latitude, e.longitude),
          width: 50,
          height: 50,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selected = e;
              });
              // Center the map on the selected event
              _mapController.move(LatLng(e.latitude, e.longitude), _mapController.camera.zoom);
            },
            child: pinIcon(categoryColor(e.category), size: selected ? 50 : 40),
          ),
        ),
      );
    }

    // User location (blue dot)
    if (_myPosition != null) {
      markers.add(
        Marker(
          point: _myPosition!,
          width: 22,
          height: 22,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
            ),
          ),
        ),
      );
    }
    return markers;
  }

  void _goToMe() {
    if (_myPosition == null) {
      showMessage(context, 'Konum henüz alınamadı. İzin verdiğinden emin ol.', error: true);
      return;
    }
    _mapController.move(_myPosition!, 14);
  }

  Future<void> _addEvent() async {
    if (!requireLogin(context)) return;
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddEventScreen()),
    );
    if (added == true) {
      _loadEvents();
    }
  }

  Future<void> _openDetail(Event e) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)),
    );
    setState(() {
      _selected = null;
    });
    _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Tümü', ...kCategories];

    return Scaffold(
      body: Stack(
        children: [
          // ---- Map ----
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: kDefaultCenter,
              initialZoom: 13,
              onTap: (tapPosition, point) {
                setState(() {
                  _selected = null;
                });
              },
            ),
            children: [
              osmTileLayer(),
              MarkerLayer(markers: _buildMarkers()),
              osmAttribution(),
            ],
          ),

          // ---- Search bar and category filter ----
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Column(
                children: [
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(color: Color(0x2E0B2540), blurRadius: 14, offset: Offset(0, 5)),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: AppColors.grey),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              setState(() {
                                _search = value;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: _events.isEmpty
                                  ? 'Etkinlik ara'
                                  : 'Etkinlik ara · ${_filteredEvents().length} sonuç',
                              border: InputBorder.none,
                              filled: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final c = categories[index];
                        final active = c == _category;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _category = c;
                              _selected = null;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? AppColors.navy : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(color: Color(0x1F0B2540), blurRadius: 6, offset: Offset(0, 2)),
                              ],
                            ),
                            child: Text(
                              c,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: active ? Colors.white : AppColors.navy,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_loading) const Center(child: CircularProgressIndicator()),

          // ---- Floating action buttons ----
          Positioned(
            right: 14,
            bottom: _selected == null ? 20 : 170,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'refresh',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: () {
                    setState(() {
                      _loading = true;
                    });
                    _loadEvents();
                  },
                  child: const Icon(Icons.refresh),
                ),
                const SizedBox(height: 10),
                FloatingActionButton.small(
                  heroTag: 'me',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: _goToMe,
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'add',
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  onPressed: _addEvent,
                  child: const Icon(Icons.add, size: 28),
                ),
              ],
            ),
          ),

          // ---- Selected event card ----
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
                    .animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: _selected == null
                  ? const SizedBox.shrink()
                  : Container(
                key: ValueKey(_selected!.id),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Color(0x380B2540), blurRadius: 24, offset: Offset(0, 8)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 50,
                          height: 54,
                          decoration: BoxDecoration(
                            color: categoryColor(_selected!.category),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${_selected!.startTime.day}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold)),
                              Text(monthShort(_selected!.startTime),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_selected!.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.navy)),
                              const SizedBox(height: 4),
                              Text(
                                '${_selected!.category} · ${formatTime(_selected!.startTime)} · ${_selected!.attendeeCount} katılımcı',
                                style: const TextStyle(fontSize: 12, color: AppColors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _openDetail(_selected!),
                      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                      child: const Text('Detayları gör'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
