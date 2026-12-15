import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

// OpenStreetMap tiles (free, no API key needed)
TileLayer osmTileLayer() {
  return TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.bulus.bulus',
  );
}

// Attribution required by the OpenStreetMap license
Widget osmAttribution() {
  return const RichAttributionWidget(
    alignment: AttributionAlignment.bottomLeft,
    attributions: [
      TextSourceAttribution('© OpenStreetMap contributors'),
    ],
  );
}

// Map pin marker
Widget pinIcon(Color color, {double size = 42}) {
  return Icon(
    Icons.location_on,
    color: color,
    size: size,
    shadows: const [Shadow(color: Colors.black38, blurRadius: 6)],
  );
}
