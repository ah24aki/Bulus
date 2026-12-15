import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/event.dart';

class ApiService {
  // Sunucu adresi derleme sırasında verilebilir:
  //   flutter run --dart-define=API_URL=http://192.168.1.10:8080/api
  // Varsayılan 10.0.2.2 = emülatörden bilgisayara giden adres
  static const String baseUrl =
      String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8080/api');
  static const Map<String, String> _json = {'Content-Type': 'application/json'};

  // Cevabı okur. Başarısızsa flutter run --release -d ce091719289a0712057esunucunun mesajını hata olarak fırlatır.
  static dynamic _handle(http.Response response, {int okMin = 200, int okMax = 299}) {
    dynamic data;
    if (response.bodyBytes.isNotEmpty) {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    }
    if (response.statusCode >= okMin && response.statusCode <= okMax) {
      return data;
    }
    if (data is Map && data['message'] != null) {
      throw Exception(data['message']);
    }
    throw Exception('Bir hata oluştu (${response.statusCode})');
  }

  static Future<http.Response> _get(String path) {
    return http.get(Uri.parse('$baseUrl$path')).timeout(const Duration(seconds: 10));
  }

  static Future<http.Response> _post(String path, Map<String, dynamic> body) {
    return http
        .post(Uri.parse('$baseUrl$path'), headers: _json, body: jsonEncode(body))
        .timeout(const Duration(seconds: 10));
  }

  // ---------- Hesap ----------
  static Future<User> register(
      String fullName, String username, String email, String password) async {
    final response = await _post('/auth/register', {
      'fullName': fullName,
      'username': username,
      'email': email,
      'password': password,
    });
    return User.fromJson(_handle(response));
  }

  static Future<User> login(String email, String password) async {
    final response = await _post('/auth/login', {'email': email, 'password': password});
    return User.fromJson(_handle(response));
  }

  // ---------- Etkinlikler ----------
  static List<Event> _toEvents(dynamic data) {
    final List<Event> list = [];
    for (var item in data) {
      list.add(Event.fromJson(item));
    }
    return list;
  }

  static Future<List<Event>> getEvents() async {
    final response = await _get('/events');
    return _toEvents(_handle(response));
  }

  static Future<List<Event>> getNearby(double lat, double lng, double radiusKm) async {
    final response = await _get('/events/nearby?lat=$lat&lng=$lng&radiusKm=$radiusKm');
    return _toEvents(_handle(response));
  }

  static Future<Event> getEvent(int id) async {
    final response = await _get('/events/$id');
    return Event.fromJson(_handle(response));
  }

  static Future<Event> createEvent({
    required String title,
    required String description,
    required String category,
    required double latitude,
    required double longitude,
    required String address,
    required DateTime startTime,
    int? capacity,
    required int organizerId,
  }) async {
    final response = await _post('/events', {
      'title': title,
      'description': description,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'startTime': startTime.toIso8601String(),
      'capacity': capacity,
      'organizerId': organizerId,
    });
    return Event.fromJson(_handle(response));
  }

  static Future<void> deleteEvent(int id, int userId) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/events/$id?userId=$userId'))
        .timeout(const Duration(seconds: 10));
    _handle(response);
  }

  static Future<void> joinEvent(int id, int userId) async {
    final response = await _post('/events/$id/join', {'userId': userId});
    _handle(response);
  }

  static Future<void> checkin(int id, int userId) async {
    final response = await _post('/events/$id/checkin', {'userId': userId});
    _handle(response);
  }

  // Dönen map: 'joined' ve 'created' listeleri
  static Future<Map<String, List<Event>>> getUserEvents(int userId) async {
    final response = await _get('/events/user/$userId');
    final data = _handle(response);
    return {
      'joined': _toEvents(data['joined']),
      'created': _toEvents(data['created']),
    };
  }
}
