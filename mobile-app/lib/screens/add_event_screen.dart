import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../services/api_service.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/osm_layers.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _capacity = TextEditingController();

  String _category = kCategories[0];
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  LatLng? _picked; // location picked on the map
  bool _mapTouched = false; // stop page scrolling while the map is dragged
  bool _loading = false;
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _address.dispose();
    _capacity.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (context, child) {
        // 24-hour format
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _time = picked;
      });
    }
  }

  String _timeText() {
    final h = _time.hour.toString().padLeft(2, '0');
    final m = _time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // Use the user's current location as the picked location
  Future<void> _useMyLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!enabled ||
          permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        showMessage(context, 'Konum izni veya konum servisi kapalı', error: true);
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final point = LatLng(position.latitude, position.longitude);
      setState(() {
        _picked = point;
      });
      _mapController.move(point, 16);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Konum alınamadı', error: true);
    }
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      showMessage(context, 'Etkinlik başlığı gir', error: true);
      return;
    }
    if (_picked == null) {
      showMessage(context, 'Haritaya dokunarak konum seç', error: true);
      return;
    }

    final start = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    if (start.isBefore(DateTime.now())) {
      showMessage(context, 'Geçmiş bir tarih seçemezsin', error: true);
      return;
    }
    int? capacity;
    if (_capacity.text.trim().isNotEmpty) {
      capacity = int.tryParse(_capacity.text.trim());
    }

    setState(() {
      _loading = true;
    });
    try {
      await ApiService.createEvent(
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        latitude: _picked!.latitude,
        longitude: _picked!.longitude,
        address: _address.text.trim(),
        startTime: start,
        capacity: capacity,
        organizerId: Session.user!.id,
      );
      if (!mounted) return;
      showMessage(context, 'Etkinlik yayınlandı');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, errorMessage(e), error: true);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Widget _pickerTile(IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F5F8),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.grey),
            const SizedBox(width: 10),
            Text(text, style: const TextStyle(color: AppColors.navy, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Etkinlik ekle')),
      body: SingleChildScrollView(
        physics: _mapTouched ? const NeverScrollableScrollPhysics() : null,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                  hintText: 'Etkinlik başlığı', prefixIcon: Icon(Icons.title)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Açıklama (isteğe bağlı)'),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in kCategories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    showCheckmark: false,
                    selectedColor: AppColors.navy,
                    labelStyle: TextStyle(
                      color: _category == c ? Colors.white : AppColors.navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _category = c;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: _pickerTile(Icons.calendar_today_outlined, formatDate(_date), _pickDate)),
                const SizedBox(width: 10),
                Expanded(
                    child: _pickerTile(Icons.access_time, _timeText(), _pickTime)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Konum',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.navy)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 230,
                child: Listener(
                  onPointerDown: (_) => setState(() {
                    _mapTouched = true;
                  }),
                  onPointerUp: (_) => setState(() {
                    _mapTouched = false;
                  }),
                  onPointerCancel: (_) => setState(() {
                    _mapTouched = false;
                  }),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: kDefaultCenter,
                      initialZoom: 14,
                      onTap: (tapPosition, point) {
                        setState(() {
                          _picked = point;
                        });
                      },
                    ),
                    children: [
                      osmTileLayer(),
                      if (_picked != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _picked!,
                              width: 50,
                              height: 50,
                              alignment: Alignment.topCenter,
                              child: pinIcon(AppColors.accent, size: 50),
                            ),
                          ],
                        ),
                      osmAttribution(),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _useMyLocation,
                icon: const Icon(Icons.my_location, size: 18),
                label: const Text('Konumumu kullan'),
              ),
            ),
            Text(
              _picked == null ? 'Konum için haritaya dokun' : 'Konum seçildi ✓',
              style: TextStyle(
                fontSize: 12,
                color: _picked == null ? AppColors.grey : AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _address,
              decoration: const InputDecoration(
                  hintText: 'Yer adı (örn. Kampüs Meydanı)',
                  prefixIcon: Icon(Icons.place_outlined)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _capacity,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: 'Kontenjan (boş = sınırsız)',
                  prefixIcon: Icon(Icons.people_outline)),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Etkinliği yayınla'),
            ),
          ],
        ),
      ),
    );
  }
}
