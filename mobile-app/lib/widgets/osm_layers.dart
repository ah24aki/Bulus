import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

// OpenStreetMap harita karoları (ücretsiz, anahtar gerekmez)
TileLayer osmTileLayer() {
  return TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.bulus.bulus',
  );
}

// OpenStreetMap lisansı gereği kaynak belirtilir
Widget osmAttribution() {
  return const RichAttributionWidget(
    alignment: AttributionAlignment.bottomLeft,
    attributions: [
      TextSourceAttribution('© OpenStreetMap contributors'),
    ],
  );
}

// Haritadaki konum işareti
Widget pinIcon(Color color, {double size = 42}) {
  return Icon(
    Icons.location_on,
    color: color,
    size: size,
    shadows: const [Shadow(color: Colors.black38, blurRadius: 6)],
  );
}
