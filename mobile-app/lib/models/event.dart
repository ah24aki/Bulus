class Event {
  final int id;
  final String title;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final String address;
  final DateTime startTime;
  final int? capacity;
  final int organizerId;
  final String organizerName;
  final int attendeeCount;
  final double? distanceKm;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.startTime,
    this.capacity,
    required this.organizerId,
    required this.organizerName,
    required this.attendeeCount,
    this.distanceKm,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      capacity: json['capacity'],
      organizerId: json['organizerId'],
      organizerName: json['organizerName'] ?? '',
      attendeeCount: json['attendeeCount'] ?? 0,
      distanceKm: json['distanceKm'] == null
          ? null
          : (json['distanceKm'] as num).toDouble(),
    );
  }
}